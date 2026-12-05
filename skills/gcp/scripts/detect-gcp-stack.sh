#!/bin/sh
# Detect GCP architecture/IaC/config signals. Read-only; local-only; no network;
# no GCP credentials; no installs. Prints an inventory and review signals, not a
# pass/fail verdict.
# Usage: detect-gcp-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root" || exit 2

EXCLUDES='--exclude-dir=.git --exclude-dir=node_modules --exclude-dir=.terraform --exclude-dir=vendor --exclude-dir=dist --exclude-dir=build --exclude-dir=.venv --exclude-dir=coverage --exclude-dir=.next --exclude-dir=target'

grep_count() {
  pattern=$1
  grep -RInE $EXCLUDES -- "$pattern" . 2>/dev/null | wc -l | tr -d '[:space:]'
}

has_pattern() {
  [ "$(grep_count "$1")" != "0" ]
}

has_file() {
  find . -type f -name "$1" -print 2>/dev/null | head -n 1 | grep -q .
}

has_dir() {
  [ -d "$1" ]
}

service_total=0
dep_total=0
risk_total=0
note_total=0

service_signal() {
  label=$1
  pattern=$2
  count=$(grep_count "$pattern")
  if [ "$count" != "0" ]; then
    printf 'service: %s=%s\n' "$label" "$count"
    service_total=$((service_total + count))
  fi
}

dep_signal() {
  label=$1
  pattern=$2
  count=$(grep_count "$pattern")
  if [ "$count" != "0" ]; then
    printf 'dep: %s=%s\n' "$label" "$count"
    dep_total=$((dep_total + count))
  fi
}

risk_signal() {
  label=$1
  pattern=$2
  count=$(grep_count "$pattern")
  if [ "$count" != "0" ]; then
    printf 'risk: %s=%s\n' "$label" "$count"
    risk_total=$((risk_total + count))
  fi
}

note() {
  printf 'note: %s\n' "$1"
  note_total=$((note_total + 1))
}

file_count=$(find . -type f 2>/dev/null | grep -vE '(^|/)(\.git|node_modules|\.terraform|vendor|dist|build|\.venv|coverage|\.next|target)/' | wc -l | tr -d '[:space:]')
tf_files=$(find . -type f \( -name '*.tf' -o -name '*.tf.json' \) 2>/dev/null | grep -vE '(^|/)(\.git|node_modules|\.terraform|vendor|dist|build)/' | wc -l | tr -d '[:space:]')

echo "== gcp stack inventory =="
printf 'root: %s\n' "$(pwd)"
printf 'files_scanned: %s\n' "$file_count"

# Ecosystems
[ -f package.json ] && echo "ecosystem: node"
[ -f pyproject.toml ] || [ -f requirements.txt ] && echo "ecosystem: python"
[ -f go.mod ] && echo "ecosystem: go"
[ -f pom.xml ] || [ -f build.gradle ] || [ -f build.gradle.kts ] && echo "ecosystem: java"
[ -f Gemfile ] && echo "ecosystem: ruby"
[ -f Cargo.toml ] && echo "ecosystem: rust"
find . -maxdepth 2 \( -name '*.csproj' -o -name '*.sln' \) 2>/dev/null | head -n 1 | grep -q . && echo "ecosystem: dotnet" || true

echo "== iac/config =="
if [ "$tf_files" != "0" ]; then
  echo "iac: terraform/opentofu ($tf_files files)"
fi
[ -f .terraform.lock.hcl ] && echo "iac: terraform-lockfile"
if has_file '*.tfstate'; then
  echo "iac: local-terraform-state-present"
fi
has_dir .terraform && echo "iac: terraform-workdir-present"
if has_pattern 'hashicorp/google|google-beta'; then
  echo "iac: google-provider"
fi
if has_pattern 'backend[[:space:]]+"gcs"'; then
  echo "iac: gcs-state-backend"
fi
if has_pattern 'resource[[:space:]]+"google_|data[[:space:]]+"google_|google_[a-z0-9_]+\.[a-z0-9_]+'; then
  echo "iac: google-resource-references"
fi

if has_file 'cloudbuild.yaml' || has_file 'cloudbuild.yml' || has_file 'cloudbuild.json'; then
  echo "config: cloud-build"
fi
if has_pattern 'serving\.knative\.dev|run\.googleapis\.com|cloud-run'; then
  echo "config: cloud-run-yaml-signal"
fi
if has_file 'app.yaml' && has_pattern 'runtime:[[:space:]]'; then
  echo "config: app-engine"
fi
if has_file 'Pulumi.yaml' && has_pattern 'gcp|google-native'; then
  echo "config: pulumi-gcp"
fi
has_file 'dbt_project.yml' && echo "config: dbt"
if has_file 'dataform.json' || has_file '*.sqlx' || has_dir definitions; then
  echo "config: dataform"
fi
if has_dir dags || has_pattern 'apache-airflow|from airflow|DAG\('; then
  echo "config: composer-airflow-signal"
fi
if has_file 'firebase.json' || has_file '.firebaserc'; then
  echo "config: firebase"
fi
if has_pattern 'kind:[[:space:]]*(Deployment|StatefulSet|DaemonSet|CronJob|Job)'; then
  echo "config: kubernetes-manifests"
fi
if has_file 'clouddeploy.yaml' || has_file 'clouddeploy.yml' || has_pattern 'deliveryPipeline|delivery_pipeline'; then
  echo "config: cloud-deploy-signal"
fi

echo "== sdk/dependency signals =="
dep_signal '@google-cloud/*' '@google-cloud/'
dep_signal 'googleapis' 'googleapis'
dep_signal 'firebase-admin' 'firebase-admin'
dep_signal 'firebase' 'firebase'
dep_signal 'functions-framework' 'functions-framework'
dep_signal 'google-auth-library' 'google-auth-library'
dep_signal 'google-cloud-*' 'google-cloud-'
dep_signal 'apache-beam' 'apache-beam'
dep_signal 'google-auth' 'google-auth'
dep_signal 'cloud.google.com/go' 'cloud\.google\.com/go'
dep_signal 'google.golang.org/api' 'google\.golang\.org/api'
dep_signal 'firebase.google.com/go' 'firebase\.google\.com/go'
dep_signal 'GoogleCloudPlatform' 'github\.com/GoogleCloudPlatform/'
dep_signal 'com.google.cloud' 'com\.google\.cloud'
dep_signal 'com.google.api' 'com\.google\.api'
dep_signal 'Google.Cloud.*' 'Google\.Cloud\.'
dep_signal 'Google.Apis.*' 'Google\.Apis\.'

echo "== service signals =="
service_signal 'GCE' 'google_compute_instance|google_compute_instance_template|google_compute_instance_group|Compute Engine'
service_signal 'GKE' 'google_container_cluster|google_container_node_pool|Google Kubernetes Engine|gke-|GKE'
service_signal 'Cloud Run' 'google_cloud_run|Cloud Run|run\.googleapis\.com|serving\.knative\.dev'
service_signal 'Cloud Functions' 'google_cloudfunctions|Cloud Functions|Cloud Run functions|functions-framework'
service_signal 'App Engine' 'google_app_engine|App Engine|app\.yaml'
service_signal 'Cloud Storage' 'google_storage_bucket|Cloud Storage|storage\.googleapis\.com|gs://'
service_signal 'Cloud SQL' 'google_sql_database_instance|Cloud SQL|sqladmin\.googleapis\.com'
service_signal 'AlloyDB' 'google_alloydb|AlloyDB'
service_signal 'Spanner' 'google_spanner|Spanner|spanner\.googleapis\.com'
service_signal 'Firestore' 'google_firestore|Firestore|firestore\.googleapis\.com'
service_signal 'Bigtable' 'google_bigtable|Bigtable|bigtable\.googleapis\.com'
service_signal 'Memorystore' 'google_redis_instance|google_memcache_instance|Memorystore|memorystore\.googleapis\.com'
service_signal 'BigQuery' 'google_bigquery|BigQuery|bigquery\.googleapis\.com'
service_signal 'Pub/Sub' 'google_pubsub|Pub/Sub|pubsub\.googleapis\.com|pubsub'
service_signal 'Dataflow' 'google_dataflow|Dataflow|dataflow\.googleapis\.com'
service_signal 'Dataproc' 'google_dataproc|Dataproc|dataproc\.googleapis\.com'
service_signal 'Composer' 'google_composer|Cloud Composer|composer\.googleapis\.com'
service_signal 'Workflows' 'google_workflows|Workflows|workflows\.googleapis\.com'
service_signal 'Cloud Tasks' 'google_cloud_tasks|Cloud Tasks|cloudtasks\.googleapis\.com'
service_signal 'Scheduler' 'google_cloud_scheduler|Cloud Scheduler|cloudscheduler\.googleapis\.com'
service_signal 'Eventarc' 'google_eventarc|Eventarc|eventarc\.googleapis\.com'
service_signal 'Artifact Registry' 'google_artifact_registry|Artifact Registry|artifactregistry\.googleapis\.com'
service_signal 'Cloud Build' 'google_cloudbuild|Cloud Build|cloudbuild\.yaml|cloudbuild\.yml|cloudbuild\.json'
service_signal 'Cloud Deploy' 'google_clouddeploy|Cloud Deploy|clouddeploy\.yaml'
service_signal 'Cloud Armor' 'google_compute_security_policy|Cloud Armor'
service_signal 'IAP' 'google_iap|Identity-Aware Proxy|IAP|iap\.googleapis\.com'
service_signal 'VPC Service Controls' 'google_access_context_manager|VPC Service Controls|VPC-SC|service perimeter'
service_signal 'Cloud KMS/CMEK' 'google_kms|Cloud KMS|cloudkms\.googleapis\.com|CMEK'
service_signal 'Secret Manager' 'google_secret_manager|Secret Manager|secretmanager\.googleapis\.com'
service_signal 'Logging/Monitoring/Trace' 'google_logging|google_monitoring|google_trace|Cloud Logging|Cloud Monitoring|Cloud Trace|ops-agent'
service_signal 'Vertex AI' 'google_vertex_ai|Vertex AI|vertexai\.googleapis\.com|aiplatform\.googleapis\.com'
service_signal 'Dataplex' 'google_dataplex|Dataplex|dataplex\.googleapis\.com'
service_signal 'Datastream' 'google_datastream|Datastream|datastream\.googleapis\.com'
service_signal 'Database Migration Service' 'google_database_migration_service|Database Migration Service|datamigration\.googleapis\.com'
service_signal 'Cloud NAT' 'google_compute_router_nat|Cloud NAT'
service_signal 'VPN/Interconnect' 'google_compute_vpn|google_compute_interconnect|Cloud VPN|Interconnect'
service_signal 'Shared VPC' 'google_compute_shared_vpc|Shared VPC|shared_vpc'
service_signal 'Binary Authorization' 'google_binary_authorization|Binary Authorization'

echo "== risk signals (review manually) =="
risk_signal 'basic-role-owner' 'roles/owner'
risk_signal 'basic-role-editor' 'roles/editor'
risk_signal 'public-principal-allUsers' 'allUsers'
risk_signal 'public-principal-allAuthenticatedUsers' 'allAuthenticatedUsers'
risk_signal 'service-account-key-resource' 'google_service_account_key'
risk_signal 'service-account-key-file' 'private_key_id|"type"[[:space:]]*:[[:space:]]*"service_account"'
risk_signal 'application-default-credentials' 'GOOGLE_APPLICATION_CREDENTIALS'
risk_signal 'static-credential-pattern' 'aws_access_key_id|aws_secret_access_key|client_secret|secret_access_key|access_key_id'
risk_signal 'open-ingress-ipv4' '0\.0\.0\.0/0'
risk_signal 'open-ingress-ipv6' '::/0'
risk_signal 'bucket-ubla-disabled' 'uniform_bucket_level_access[[:space:]]*=[[:space:]]*false'
risk_signal 'public-access-prevention-inherited' 'public_access_prevention[[:space:]]*=[[:space:]]*"inherited"'
risk_signal 'deletion-protection-disabled' 'deletion_protection[[:space:]]*=[[:space:]]*false'
risk_signal 'force-destroy-enabled' 'force_destroy[[:space:]]*=[[:space:]]*true'
risk_signal 'gke-private-endpoint-disabled' 'enable_private_endpoint[[:space:]]*=[[:space:]]*false'
risk_signal 'gke-private-nodes-disabled' 'enable_private_nodes[[:space:]]*=[[:space:]]*false'
risk_signal 'default-or-auto-network' 'auto_create_subnetworks[[:space:]]*=[[:space:]]*true|name[[:space:]]*=[[:space:]]*"default"'
risk_signal 'cloudsql-public-ipv4' 'ipv4_enabled[[:space:]]*=[[:space:]]*true'
risk_signal 'backup-disabled-single-line' 'backup_configuration[^}]*enabled[[:space:]]*=[[:space:]]*false'

echo "== review notes =="
if [ "$tf_files" != "0" ]; then
  note 'Terraform/OpenTofu present: review plan, drift detection, and console changes.'
  if ! has_file '.terraform.lock.hcl'; then
    note 'No .terraform.lock.hcl: provider/module pinning and lockfile review unverified.'
  fi
  if has_pattern 'google-beta'; then
    note 'google-beta provider usage: verify beta/preview support and fallback.'
  fi
  if ! has_pattern 'google_org_policy_policy'; then
    note 'No google_org_policy_policy signal: verify org policy guardrails.'
  fi
  if ! has_pattern 'google_access_context_manager_service_perimeter'; then
    note 'No VPC Service Controls perimeter signal: verify sensitive-data perimeters.'
  fi
  if ! has_pattern 'google_billing_budget'; then
    note 'No google_billing_budget signal: verify budgets and cost alerts.'
  fi
  if ! has_pattern 'labels[[:space:]]*='; then
    note 'No labels signal in IaC: verify owner/environment/cost allocation labels.'
  fi
  if ! has_pattern 'google_logging_(project|folder|organization)_sink'; then
    note 'No central log sink signal: verify audit log aggregation and retention.'
  fi
  if ! has_pattern 'google_monitoring_alert_policy'; then
    note 'No alert policy signal: verify SLO/error alerting.'
  fi
  if ! has_pattern 'google_kms_crypto_key' && has_pattern 'google_(bigquery|sql|storage_bucket|pubsub|spanner|alloydb|firestore|bigtable)'; then
    note 'Data services present but no google_kms_crypto_key signal: verify CMEK requirement.'
  fi
  if has_pattern 'google_pubsub_subscription' && ! has_pattern 'dead_letter_policy'; then
    note 'Pub/Sub subscription without dead_letter_policy signal: verify DLQ/retry.'
  fi
  if has_pattern 'google_bigquery_table' && ! has_pattern 'time_partitioning|range_partitioning'; then
    note 'BigQuery table without partitioning signal: verify partition/cluster cost control.'
  fi
  if has_pattern 'google_container_cluster'; then
    if ! has_pattern 'workload_identity_config|workload_pool'; then
      note 'GKE cluster without Workload Identity signal: verify keyless pod identity.'
    fi
    if ! has_pattern 'network_policy|datapath_provider'; then
      note 'GKE cluster without network policy/Dataplane V2 signal: verify enforcement.'
    fi
    if ! has_pattern 'binary_authorization'; then
      note 'GKE cluster without Binary Authorization signal: verify image admission.'
    fi
    if ! has_pattern 'maintenance_policy|maintenance_window|maintenance_exclusion'; then
      note 'GKE cluster without maintenance window signal: verify upgrade control.'
    fi
    if ! has_pattern 'private_cluster_config'; then
      note 'GKE cluster without private_cluster_config signal: verify public exposure.'
    fi
  fi
  if has_pattern 'google_sql_database_instance' && ! has_pattern 'backup_configuration'; then
    note 'Cloud SQL instance without backup_configuration signal: verify backups/PITR.'
  fi
  if has_pattern 'google_storage_bucket'; then
    if ! has_pattern 'uniform_bucket_level_access'; then
      note 'Cloud Storage bucket without UBLA signal: verify access model.'
    fi
    if ! has_pattern 'public_access_prevention'; then
      note 'Cloud Storage bucket without public access prevention signal: review exposure.'
    fi
  fi
  if has_pattern 'google_compute_network' && ! has_pattern 'google_compute_firewall'; then
    note 'VPC without firewall signal: verify default-deny/ingress controls.'
  fi
  if has_pattern 'google_compute_subnetwork' && ! has_pattern 'private_ip_google_access'; then
    note 'Subnetwork without private_ip_google_access signal: verify private API egress.'
  fi
fi

echo "== tests/docs =="
test_docs=$(grep -RIl $EXCLUDES -E 'gcp|google cloud|gke|bigquery|dataflow|pub/sub|pubsub' test tests spec e2e docs 2>/dev/null | head -n 20 || true)
if [ -n "$test_docs" ]; then
  printf '%s\n' "$test_docs"
else
  echo "no GCP test/doc files found"
fi

echo "== counts =="
printf 'tf_files: %s\n' "$tf_files"
printf 'gcp_service_signal_hits: %s\n' "$service_total"
printf 'dependency_signal_hits: %s\n' "$dep_total"
printf 'risk_signal_hits: %s\n' "$risk_total"
printf 'review_notes: %s\n' "$note_total"

echo "== done =="
exit 0
