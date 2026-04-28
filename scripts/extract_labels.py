import spacy
import pdb

import collections
from collections import Counter

nlp = spacy.load('en_core_web_lg')


def most_common(lst, n_words):
    """
    Return the n most common words in a list of words.
    """
    counter = collections.Counter(lst)
    return counter.most_common(n_words)


def extract_labels_refactor(category_docs):
    roots = []
    nouns = []

    root = ''
    noun1 = ''
    noun2 = ''

    for i in range(len(category_docs)):
        if not category_docs[i] == "":
            doc = nlp(category_docs[i])
            for j in range(len(doc)):
                token = doc[j]
                if not token.is_stop:
                    if token.dep_ == 'ROOT':
                        root_temp = token.text.lower()
                        if j + 1 < len(doc):
                            roots.append((root_temp, doc[j + 1].text.lower()))
                        else:
                            roots.append((root_temp, ""))
                    elif token.pos_ == 'NOUN':
                        nouns.append(token.text.lower())
    if len(roots) > 0:
        root = most_common(roots, 1)[0][0]
    if len(nouns) > 0:
        noun1 = most_common(nouns, 1)[0][0]
    if len(set(nouns)) > 1:
        noun2 = most_common(nouns, 2)[1][0]

    label_words = list(root)

    for word in [noun2, noun1]:  # se si usa set si ottengono label con le parole disordinate
        if word not in label_words:
            label_words.append(word)

    if '' in label_words:
        label_words.remove('')

    label = ' '.join(label_words)
    return label
    
def labels_generator(dataset, target_col, text_col):
    labels_mapping = {}
    for label in set(dataset[target_col]):
        if label == -1:
            labels_mapping[label] = 'outliers'
        else:
            labels_mapping[label] = extract_labels_refactor(list(dataset[dataset[target_col] == label][text_col]))
    dataset.rename(columns={target_col: target_col + "_id"}, inplace=True)  # rename id
    dataset[target_col] = dataset[target_col + "_id"].map(labels_mapping)
    return dataset
    

