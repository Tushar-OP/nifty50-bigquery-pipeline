resource "google_bigquery_dataset" "stock_dataset" {

  dataset_id = "stock_data"
  location   = "US"

  description = "Dataset for storing stock prices"

}

resource "google_bigquery_table" "daily_prices" {

  dataset_id = google_bigquery_dataset.stock_dataset.dataset_id
  table_id   = "daily_prices"

  deletion_protection = false

  schema = <<EOF
[
  {"name":"timestamp","type":"TIMESTAMP"},
  {"name":"ticker","type":"STRING"},
  {"name":"close_price","type":"FLOAT"},
  {"name":"volume","type":"INTEGER"},
  {"name":"pipeline_run_id","type":"STRING"}
]
EOF

  time_partitioning {
    type  = "DAY"
    field = "timestamp"
  }

}