resource "google_cloud_run_v2_job" "stock_job" {

  name     = "nifty-stock-job"
  location = "us-central1"

  template {

    template {

      service_account = google_service_account.cloud_run_sa.email

      containers {

        image = "us-central1-docker.pkg.dev/${var.project_id}/stock-repo/nifty-stock-job"

        env {
            name  = "GOOGLE_CLOUD_PROJECT"
            value = var.project_id
        }

        }

      max_retries = 1
      timeout     = "300s"

    }

  }

}