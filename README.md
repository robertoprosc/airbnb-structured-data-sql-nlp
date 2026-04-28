# Airbnb Structured Data Engineering Project

Portfolio-ready academic project that combines:
- relational database design for Airbnb-style listings, hosts, amenities, and reviews
- ETL pipeline from raw CSV exports into PostgreSQL
- analytical SQL query set for business insights
- NLP embedding + clustering workflow for review comments

## Project structure

```text
PROGETTO DEFINITIVO _ DATI STRUTTURATI/
|-- sql/
|   |-- ddl.sql
|   |-- dml.sql
|   `-- queries.sql
|-- scripts/
|   |-- split_airbnb_files.py
|   |-- comments_st_clustering.py
|   |-- extract_labels.py
|   `-- comment_vectorize_legacy.py
|-- docs/
|   |-- project_report.pdf
|   |-- report_source.tex
|   |-- diagrams/
|   `-- notes/
|-- data/
|   |-- raw/                 # ignored by git
|   `-- processed/           # ignored by git
|-- results/
|   `-- clustering/          # ignored by git
|-- .gitignore
|-- requirements.txt
`-- README.md
```

## Requirements

- Python 3.10+
- PostgreSQL 13+ (or compatible)
- `pip`

Install dependencies:

```powershell
cd "C:\Users\r.proscia\VS_Projects\PROGETTI ACCADEMICI\PROGETTO DEFINITIVO _ DATI STRUTTURATI"
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
```

NLP model setup:

```powershell
python -m nltk.downloader punkt stopwords
python -m spacy download en_core_web_lg
```

## Data preparation

1. Place source Airbnb CSV in `data/raw/listings_NY.csv`.
2. Split the source file into normalized CSVs:

```powershell
python scripts/split_airbnb_files.py --input data/raw/listings_NY.csv --out-dir data/processed/splitted
```

Generated files:
- `data/processed/splitted/apartments.csv`
- `data/processed/splitted/hosts.csv`
- `data/processed/splitted/listings.csv`

## PostgreSQL workflow

Create database (example):

```sql
CREATE DATABASE airbnb;
```

Execute SQL files in order:

```powershell
psql -d airbnb -f sql/ddl.sql
psql -d airbnb -f sql/dml.sql
psql -d airbnb -f sql/queries.sql
```

Note: `sql/dml.sql` currently includes absolute Windows paths for COPY commands.  
Before execution, replace them with your local `data/processed/splitted/...` paths.

## Comment clustering pipeline

Run embedding + UMAP + HDBSCAN clustering:

```powershell
python scripts/comments_st_clustering.py --hmode hbscan --min_samp 10 --min_clust 200 --n_insert 10000 --db_name airbnb --db_user postgres --db_pass YOUR_PASSWORD --db_host localhost --db_port 5432 --out_file results/clustering/results_clustering.csv
```

## Suggested GitHub repo name

`airbnb-structured-data-sql-nlp`

## Suggested first commit message

`Initial commit: structured Airbnb DB design, ETL SQL workflow, and NLP clustering pipeline`

