resource "google_cloud_scheduler_job" "stock_pipeline_schedule" {

  name        = "daily-stock-pipeline"
  description = "Runs the Nifty stock ingestion pipeline daily"
  schedule    = "20 12 * * *"

  time_zone = "UTC"

  http_target {

    http_method = "POST"

    uri = "https://us-central1-run.googleapis.com/apis/run.googleapis.com/v1/namespaces/${var.project_id}/jobs/nifty-stock-job:run"

    oauth_token {
      service_account_email = google_service_account.cloud_run_sa.email
    }

  }

}