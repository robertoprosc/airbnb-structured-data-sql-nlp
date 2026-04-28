from sentence_transformers import SentenceTransformer
import re
import nltk
from nltk.corpus import stopwords
import psycopg2
import time 
from pathlib import Path

import hdbscan
import umap


import numpy as np
import pandas as pd

from extract_labels import labels_generator

import argparse

def preprocess_comment(comment):

    # Convert to lowercase
    comment = comment.lower()

    # Remove punctuation and special characters
    comment = re.sub(r'[^\w\s]', '', comment)
    comment = re.sub(r'[^\w\s\u4e00-\u9fa5]', '', comment)

    # Tokenization (split into words)
    words = nltk.word_tokenize(comment)

    # Remove stopwords
    stop_words = set(stopwords.words('english'))
    words = [word for word in words if word not in stop_words]

    # Join the words back into a string
    preprocessed_comment = ' '.join(words)

    return preprocessed_comment





def main():

   parser = argparse.ArgumentParser()
   parser.add_argument("--hmode", help="If set to hdbscan, skip insertion and run clustering only",default="hbscan")
   parser.add_argument("--min_samp", help="min_samples of  HDBSCAN",default="10")
   parser.add_argument("--min_clust", help="min_cluster_size of  HDBSCAN",default="200")
   parser.add_argument("--n_insert", help="number of of embeddings inserted in TextVector table",default="10000")
   parser.add_argument("--db_name", default="postgres", help="PostgreSQL database name")
   parser.add_argument("--db_user", default="postgres", help="PostgreSQL user")
   parser.add_argument("--db_pass", default="root", help="PostgreSQL password")
   parser.add_argument("--db_host", default="localhost", help="PostgreSQL host")
   parser.add_argument("--db_port", default="5432", help="PostgreSQL port")
   parser.add_argument(
       "--out_file",
       default="results/clustering/results_clustering.csv",
       help="Output CSV path for clustering results",
   )
   args = parser.parse_args()

   print("Trying to connect with DB..")
   time.sleep(1)
   conn = psycopg2.connect(
       database=args.db_name,
       user=args.db_user,
       password=args.db_pass,
       host=args.db_host,
       port=args.db_port,
   )
   cur = conn.cursor()
   print("Connection established..")
   time.sleep(1)
   
   

   model = SentenceTransformer('bert-base-nli-mean-tokens')
   
   
   # Step 1: Retrieve comments from the Review table
   cur.execute("SELECT id, comments FROM imp_reviews")
   comments_data = cur.fetchall()
   
   count=0
   if  not args.hmode=='hdbscan':
    # Iterate through the comments, preprocess, and insert into TextVector table
    for row in comments_data:
        
        ID_review, comment = row
        # Preprocess the comment if needed
        preprocessed_comment = preprocess_comment(comment)  # Implement your preprocessing function
        preprocessed_comment.encode(encoding = 'UTF-8', errors = 'strict')
        # Embed the preprocessed comment and cast in byte
        #comment_embedding = model.encode([preprocessed_comment]).tobytes()
        comment_embedding = model.encode([preprocessed_comment])
        embedding_bytes =comment_embedding.tobytes()
        
        cur.execute("INSERT INTO TextVector (ID_review, embedding,preprocessed_comments) VALUES (%s, %s, %s)", (ID_review, embedding_bytes, preprocessed_comment ))
        print(f"Inserting the : {count} record with this ID : {ID_review}")
        
        count+=1
        if count==int(args.n_insert):
            break
    
   conn.commit()
   
   print("Reading data from TextVector...")
   cur.execute("SELECT id_review,embedding,preprocessed_comments FROM TextVector")
   embed_data = cur.fetchall()
   print(f"Readed {len(embed_data)} rows ..")
   
   
   embedding=[]
   comments=[]
   
   processed_df = pd.DataFrame()
   
   for row in embed_data:
       id_review,embed,preprocessed_comments=row
       
       embedding.append(np.frombuffer(embed,dtype=np.float32))
       comments.append(preprocessed_comments)
       
   processed_df['preprocessed_comments']=list(comments)
   
   print("UMAP reducing ...")
   reducer = umap.UMAP(n_components=6,metric='cosine')
   umap_embeddings = reducer.fit_transform(embedding)
   
   #HDBSCAN ----- UNSUPERVISED CLUSTERING ------
   time.sleep(1)
   print("Executing Unsupervised clustering with HDBSCAN ...")
   # Fit the HDBSCAN model to the embeddings in the Sentences table.
   clusterer = hdbscan.HDBSCAN(min_samples=int(args.min_samp),
                               min_cluster_size=int(args.min_clust),
                               gen_min_span_tree=True,
                               cluster_selection_method='leaf',
                               metric='euclidean').fit(umap_embeddings)
   
   print("Fitting the model ...")
   
   
   
   # Find the clusters and assign each sentence to a cluster.
   labels = clusterer.labels_
   validity = clusterer.relative_validity_
   
   processed_df['cluster_probabilities']=list(clusterer.probabilities_)
   
   processed_df['cluster']=list(labels)
   
   time.sleep(1)
   print(f"Number of cluisters : {len(set(list(labels)))}")
   
   print("Generating labels using spacy ...")
   processed_df= labels_generator(dataset=processed_df,target_col='cluster',text_col='preprocessed_comments')
   
   time.sleep(1)
   print("Saving the dataframe..") 
   out_file = Path(args.out_file)
   out_file.parent.mkdir(parents=True, exist_ok=True)
   processed_df.to_csv(out_file,sep=";",index=False)
   time.sleep(1)
   print(f"Clustering Score :{validity}")
   
   conn.close()
    
if __name__ == "__main__":
    start_time = time.time()
    main()
    print(f"Total  service time: {(time.time() - start_time) /60}")



