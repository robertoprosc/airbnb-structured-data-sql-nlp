from __future__ import annotations

import argparse
from pathlib import Path

import pandas as pd


APARTMENT_COLUMNS = [
    "id",
    "listing_url",
    "name",
    "description",
    "picture_url",
    "street",
    "neighbourhood_cleansed",
    "city",
    "state",
    "zipcode",
    "country_code",
    "country",
    "property_type",
    "accommodates",
    "bathrooms",
    "bedrooms",
    "beds",
    "amenities",
    "square_feet",
    "price",
    "weekly_price",
    "monthly_price",
    "security_deposit",
    "cleaning_fee",
    "minimum_nights",
    "maximum_nights",
]

HOST_COLUMNS = [
    "listing_url",
    "name",
    "description",
    "picture_url",
    "host_id",
    "host_url",
    "host_name",
    "host_since",
    "host_about",
    "host_response_time",
    "host_response_rate",
    "host_is_superhost",
    "host_picture_url",
    "host_listings_count",
    "host_verifications",
    "host_identity_verified",
]


def main() -> None:
    parser = argparse.ArgumentParser(description="Split Airbnb listings into normalized CSV files.")
    parser.add_argument(
        "--input",
        default="data/raw/listings_NY.csv",
        help="Path to source listings CSV.",
    )
    parser.add_argument(
        "--out-dir",
        default="data/processed/splitted",
        help="Output directory for generated CSV files.",
    )
    args = parser.parse_args()

    input_path = Path(args.input)
    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    listings = pd.read_csv(input_path, low_memory=False)
    print(f"Loaded dataset from: {input_path}")
    print("Splitting files...")

    apartments = listings[APARTMENT_COLUMNS]
    hosts = listings[HOST_COLUMNS]
    listings_reduced = listings.drop(columns=HOST_COLUMNS)

    apartments.to_csv(out_dir / "apartments.csv", index=False)
    hosts.to_csv(out_dir / "hosts.csv", index=False)
    listings_reduced.to_csv(out_dir / "listings.csv", index=False)
    print(f"Saved split files to: {out_dir}")


if __name__ == "__main__":
    main()


