import yfinance as yf
import pandas as pd
from google.cloud import bigquery
from datetime import datetime, UTC
import uuid
import logging
import os

logging.basicConfig(level=logging.INFO)

PROJECT_ID = os.environ.get("GOOGLE_CLOUD_PROJECT")
DATASET = "stock_data"
TABLE = "daily_prices"

STOCKS = ["RELIANCE.NS", "TCS.NS", "INFY.NS"]


def fetch_stock_data(run_id):

    logging.info("Fetching stock data...")

    records = []

    for stock in STOCKS:

        ticker = yf.Ticker(stock)
        hist = ticker.history(period="1d")

        if hist.empty:
            logging.warning(f"No data found for {stock}")
            continue

        close_price = float(hist["Close"].iloc[-1])
        volume = int(hist["Volume"].iloc[-1])

        records.append({
            "timestamp": datetime.now(UTC),
            "ticker": stock.replace(".NS", ""),
            "close_price": close_price,
            "volume": volume,
            "pipeline_run_id": run_id
        })

    df = pd.DataFrame(records)

    logging.info(f"Fetched {len(df)} rows")

    return df


def load_to_bigquery(df):

    client = bigquery.Client(project=PROJECT_ID)

    table_id = f"{PROJECT_ID}.{DATASET}.{TABLE}"

    job_config = bigquery.LoadJobConfig(
        write_disposition="WRITE_APPEND"
    )

    logging.info("Loading data into BigQuery...")

    job = client.load_table_from_dataframe(
        df,
        table_id,
        job_config=job_config
    )

    job.result()

    logging.info("Data successfully loaded!")


def main():

    run_id = str(uuid.uuid4())

    df = fetch_stock_data(run_id)

    if not df.empty:
        load_to_bigquery(df)
    else:
        logging.warning("No data to insert")


if __name__ == "__main__":
    main()