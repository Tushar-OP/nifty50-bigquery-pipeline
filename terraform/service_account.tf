resource "google_service_account" "cloud_run_sa" {

  account_id   = "cloud-run-bq-writer"
  display_name = "Cloud Run BigQuery Writer"

}

resource "google_project_iam_member" "bq_editor" {

  project = var.project_id

  role   = "roles/bigquery.dataEditor"

  member = "serviceAccount:${google_service_account.cloud_run_sa.email}"

}

resource "google_project_iam_member" "bq_job_user" {

  project = var.project_id
  
  role    = "roles/bigquery.jobUser"
  
  member  = "serviceAccount:${google_service_account.cloud_run_sa.email}"

}

resource "google_project_iam_member" "cloud_run_invoker" {

  project = var.project_id
  
  role    = "roles/run.invoker"

  member  = "serviceAccount:${google_service_account.cloud_run_sa.email}"

}