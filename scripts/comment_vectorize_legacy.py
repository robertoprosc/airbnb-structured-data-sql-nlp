from sentence_transformers import SentenceTransformer
import re
import nltk
from nltk.corpus import stopwords
import psycopg2
import pdb  # Use the appropriate database library for your DBMS

# Connect to your database
conn = psycopg2.connect(database="your_db", user="your_user", password="your_password", host="your_host", port="your_port")
cur = conn.cursor()

model = SentenceTransformer('bert-base-nli-mean-tokens')

# Define a function to preprocess comments
def preprocess_comment(comment):
    # Convert to lowercase
    comment = comment.lower()

    # Remove punctuation and special characters
    comment = re.sub(r'[^\w\s]', '', comment)

    # Tokenization (split into words)
    words = nltk.word_tokenize(comment)

    # Remove stopwords
    stop_words = set(stopwords.words('english'))
    words = [word for word in words if word not in stop_words]

    # Join the words back into a string
    preprocessed_comment = ' '.join(words)

    return preprocessed_comment

# Step 1: Retrieve comments from the Review table
cur.execute("SELECT ID_review, Comments FROM Review")
comments_data = cur.fetchall()

# Iterate through the comments, preprocess, and insert into TextVector table
for row in comments_data:
    
    ID_review, comment = row
    # Preprocess the comment if needed
    preprocessed_comment = preprocess_comment(comment)  # Implement your preprocessing function
    
    # Embed the preprocessed comment
    comment_embedding = model.encode([preprocessed_comment])
    
    # Convert the embedding to a string representation (you may choose a different format)
    embedding_str = ' '.join(str(val) for val in comment_embedding[0])

    cur.execute("INSERT INTO TextVector (ID_review, Comment_vector) VALUES (%s, %s)", (ID_review, comment_vector))

# Commit changes and close the connection
conn.commit()
conn.close()
