import requests
from pathlib import Path

# Create directory
RAW = Path(__file__).parent / "data" / "raw"
RAW.mkdir(parents=True, exist_ok=True)

# Dataset URLs
urls = {
    "listings.csv.gz": "https://data.insideairbnb.com/the-netherlands/north-holland/amsterdam/2026-09-16/data/listings.csv.gz",
    "reviews.csv.gz": "https://data.insideairbnb.com/the-netherlands/north-holland/amsterdam/2026-09-16/data/reviews.csv.gz"
}

# Download datasets
for filename, url in urls.items():

    print(f"Downloading {filename}...")

    response = requests.get(url, timeout=120)
    response.raise_for_status()

    filepath = RAW / filename

    with open(filepath, "wb") as file:
        file.write(response.content)

    print(f"{filename} downloaded successfully!")

print("Download completed!")