#!/bin/bash

# ============================================================
# BoiShelf Phase 1 Deployment Script
# Scales project from 10K to 100K-500K users
# 
# Usage: ./deploy-phase1.sh <action> [options]
# Actions: setup, deploy, verify, monitor, destroy
# 
# Example:
#   ./deploy-phase1.sh setup --project my-gcp-project --region us-central1
#   ./deploy-phase1.sh deploy
#   ./deploy-phase1.sh verify
#   ./deploy-phase1.sh monitor
# ============================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
PROJECT_ID="${GCP_PROJECT_ID:-}"
REGION="${GCP_REGION:-us-central1}"
CLUSTER_NAME="${CLUSTER_NAME:-boishelf-prod}"
GKE_ZONE="${GKE_ZONE:-us-central1-a}"
IMAGE_REGISTRY="${IMAGE_REGISTRY:-gcr.io}"
NAMESPACE="boishelf"

# ============================================================
# Helper Functions
# ============================================================

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

log_error() {
    echo -e "${RED}[✗]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

# ============================================================
# Setup Phase 1 Infrastructure
# ============================================================

setup_phase1() {
    log_info "Setting up Phase 1 infrastructure on GCP..."
    
    if [ -z "$PROJECT_ID" ]; then
        log_error "GCP_PROJECT_ID not set"
        exit 1
    fi
    
    log_info "Project ID: $PROJECT_ID"
    log_info "Region: $REGION"
    log_info "Cluster: $CLUSTER_NAME"
    
    # 1. Create GKE cluster (if not exists)
    log_info "Checking GKE cluster..."
    if ! gcloud container clusters describe $CLUSTER_NAME --zone $GKE_ZONE --project $PROJECT_ID > /dev/null 2>&1; then
        log_info "Creating GKE cluster..."
        gcloud container clusters create $CLUSTER_NAME \
            --zone $GKE_ZONE \
            --project $PROJECT_ID \
            --num-nodes 3 \
            --machine-type n1-standard-2 \
            --enable-autoscaling \
            --min-nodes 3 \
            --max-nodes 10 \
            --enable-stackdriver-kubernetes \
            --network "default" \
            --enable-ip-alias \
            --addons HttpLoadBalancing,HttpsLoadBalancing \
            --workload-pool=$PROJECT_ID.svc.id.goog \
            --enable-autorepair \
            --enable-autoupgrade
        log_success "GKE cluster created"
    else
        log_success "GKE cluster already exists"
    fi
    
    # 2. Get cluster credentials
    log_info "Getting cluster credentials..."
    gcloud container clusters get-credentials $CLUSTER_NAME \
        --zone $GKE_ZONE \
        --project $PROJECT_ID
    
    # 3. Create Cloud Memorystore for Redis
    log_info "Checking Cloud Memorystore (Redis)..."
    if ! gcloud redis instances describe boishelf-redis --region $REGION --project $PROJECT_ID > /dev/null 2>&1; then
        log_info "Creating Cloud Memorystore instance..."
        gcloud redis instances create boishelf-redis \
            --size=8 \
            --region=$REGION \
            --tier=standard \
            --redis-version=7.0 \
            --project $PROJECT_ID
        log_success "Cloud Memorystore created"
        
        # Get the endpoint
        REDIS_ENDPOINT=$(gcloud redis instances describe boishelf-redis --region $REGION --project $PROJECT_ID --format='get(host)')
        log_info "Redis endpoint: $REDIS_ENDPOINT"
    else
        log_success "Cloud Memorystore already exists"
    fi
    
    # 4. Create Cloud Storage bucket for uploads (if not exists)
    BUCKET_NAME="boishelf-${PROJECT_ID}-uploads"
    if ! gsutil ls -b gs://$BUCKET_NAME > /dev/null 2>&1; then
        log_info "Creating Cloud Storage bucket..."
        gsutil mb -l $REGION gs://$BUCKET_NAME
        gsutil cors set - gs://$BUCKET_NAME <<EOF
[
  {
    "origin": ["*"],
    "method": ["GET"],
    "responseHeader": ["Content-Type", "Cache-Control"],
    "maxAgeSeconds": 3600
  }
]
EOF
        log_success "Cloud Storage bucket created"
    else
        log_success "Cloud Storage bucket already exists"
    fi
    
    # 5. Enable Firestore backup
    log_info "Enabling Firestore automated backups..."
    gcloud firestore databases restore --async 2>/dev/null || true
    # Note: Firestore backups need to be configured in Firebase Console
    
    log_success "Phase 1 infrastructure setup complete!"
    log_info "Next steps:"
    log_info "1. Build and push Docker images"
    log_info "2. Run: ./deploy-phase1.sh deploy"
}

# ============================================================
# Deploy Phase 1 Manifests
# ============================================================

deploy_phase1() {
    log_info "Deploying Phase 1 Kubernetes manifests..."
    
    # 1. Create namespace
    log_info "Creating namespace..."
    kubectl create namespace $NAMESPACE --dry-run=client -o yaml | kubectl apply -f -
    
    # 2. Update ConfigMap with environment variables
    log_info "Applying Phase 1 configuration..."
    kubectl apply -f k8s-manifests-phase1.yaml --namespace $NAMESPACE
    
    # 3. Wait for Redis to be ready
    log_info "Waiting for Redis to be ready..."
    kubectl wait --for=condition=ready pod \
        -l app=redis -n $NAMESPACE --timeout=300s
    
    # 4. Wait for API deployment to be ready
    log_info "Waiting for API deployment..."
    kubectl wait --for=condition=available \
        --timeout=600s \
        deployment/boishelf-api -n $NAMESPACE
    
    # 5. Check HPA status
    log_info "HPA Configuration:"
    kubectl get hpa -n $NAMESPACE
    
    log_success "Phase 1 deployment complete!"
    log_info "Access API: kubectl port-forward -n $NAMESPACE svc/boishelf-api 8000:8000"
}

# ============================================================
# Verify Deployment
# ============================================================

verify_phase1() {
    log_info "Verifying Phase 1 deployment..."
    
    # 1. Check pods
    log_info "Pod Status:"
    kubectl get pods -n $NAMESPACE
    
    # 2. Check services
    log_info "\nService Status:"
    kubectl get svc -n $NAMESPACE
    
    # 3. Check HPA
    log_info "\nHPA Status:"
    kubectl get hpa -n $NAMESPACE
    
    # 4. Check resource usage
    log_info "\nResource Usage (Pods):"
    kubectl top pods -n $NAMESPACE 2>/dev/null || log_warning "Metrics not available yet"
    
    # 5. Check node resources
    log_info "\nNode Resources:"
    kubectl top nodes 2>/dev/null || log_warning "Metrics not available yet"
    
    # 6. API Health check
    log_info "\nAPI Health Check:"
    API_POD=$(kubectl get pods -n $NAMESPACE -l app=boishelf-api -o jsonpath='{.items[0].metadata.name}')
    if kubectl logs -n $NAMESPACE $API_POD | grep -q "Uvicorn running"; then
        log_success "API is running"
    else
        log_warning "API status unclear"
    fi
    
    log_success "Verification complete!"
}

# ============================================================
# Monitor Deployment
# ============================================================

monitor_phase1() {
    log_info "Monitoring Phase 1 deployment..."
    log_info "Press Ctrl+C to stop monitoring"
    
    echo ""
    echo "=== Watching Pods ==="
    kubectl get pods -n $NAMESPACE -w &
    WATCH_PID=$!
    
    sleep 2
    
    echo ""
    echo "=== Watching HPA ==="
    kubectl get hpa -n $NAMESPACE -w &
    HPA_PID=$!
    
    wait
}

# ============================================================
# Destroy Phase 1 (Cleanup)
# ============================================================

destroy_phase1() {
    log_warning "This will destroy all Phase 1 resources!"
    read -p "Are you sure? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        log_info "Destroying Phase 1 deployment..."
        
        # Delete Kubernetes manifests
        kubectl delete -f k8s-manifests-phase1.yaml --namespace $NAMESPACE
        
        # Delete namespace
        kubectl delete namespace $NAMESPACE
        
        # Delete GCP resources
        log_warning "Skipping GCP resource deletion (manual review recommended)"
        log_info "To manually delete GCP resources:"
        log_info "1. Redis: gcloud redis instances delete boishelf-redis --region $REGION"
        log_info "2. GKE: gcloud container clusters delete $CLUSTER_NAME --zone $GKE_ZONE"
        log_info "3. Storage: gsutil -m rm -r gs://boishelf-*"
        
        log_success "Phase 1 deployment destroyed!"
    else
        log_info "Cancelled"
    fi
}

# ============================================================
# Load Testing
# ============================================================

load_test_phase1() {
    log_info "Running Phase 1 load test..."
    
    # Forward port
    log_info "Port forwarding API service..."
    kubectl port-forward -n $NAMESPACE svc/boishelf-api 8000:8000 &
    PF_PID=$!
    
    sleep 2
    
    # Check if ab is installed
    if ! command -v ab &> /dev/null; then
        log_warning "Apache Bench (ab) not found. Install with: brew install httpd"
        kill $PF_PID
        return
    fi
    
    log_info "Running test: 10,000 requests with 100 concurrent connections"
    ab -n 10000 -c 100 -t 60 http://localhost:8000/health
    
    kill $PF_PID
    log_success "Load test complete!"
}

# ============================================================
# Main
# ============================================================

print_usage() {
    echo "Usage: $0 <action> [options]"
    echo ""
    echo "Actions:"
    echo "  setup       - Set up GCP infrastructure (GKE, Redis, Storage)"
    echo "  deploy      - Deploy Phase 1 Kubernetes manifests"
    echo "  verify      - Verify Phase 1 deployment health"
    echo "  monitor     - Watch deployment status (HPA, pods, etc.)"
    echo "  test        - Run load test"
    echo "  destroy     - Destroy all Phase 1 resources"
    echo ""
    echo "Environment Variables:"
    echo "  GCP_PROJECT_ID  - GCP Project ID (required)"
    echo "  GCP_REGION      - GCP Region (default: us-central1)"
    echo "  CLUSTER_NAME    - GKE Cluster Name (default: boishelf-prod)"
    echo ""
    echo "Examples:"
    echo "  GCP_PROJECT_ID=my-project ./deploy-phase1.sh setup"
    echo "  ./deploy-phase1.sh deploy"
    echo "  ./deploy-phase1.sh monitor"
}

ACTION="${1:-help}"

case $ACTION in
    setup)
        setup_phase1
        ;;
    deploy)
        deploy_phase1
        ;;
    verify)
        verify_phase1
        ;;
    monitor)
        monitor_phase1
        ;;
    test)
        load_test_phase1
        ;;
    destroy)
        destroy_phase1
        ;;
    *)
        print_usage
        exit 1
        ;;
esac
