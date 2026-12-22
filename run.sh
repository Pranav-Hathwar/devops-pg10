(
set -e
if [ "$(basename -- "$0")" = "run.sh" ] && [ -f "$0" ]; then
  cd "$(dirname -- "$0")"
elif [ "$(basename "$PWD")" != "devops-pg10" ]; then
  [ -d devops-pg10 ] || git clone https://github.com/Pranav-Hathwar/devops-pg10.git
  cd devops-pg10
fi
command -v docker >/dev/null || {
  sudo apt-get update
  sudo apt-get install -y docker.io
  sudo systemctl enable --now docker
  sudo usermod -aG docker "$USER"
  echo "Docker is installed. Log out, log in again, then run this script again"
  exit 1
}
command -v minikube >/dev/null || {
  curl -Lo /tmp/minikube-linux-amd64 https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
  sudo install /tmp/minikube-linux-amd64 /usr/local/bin/minikube
  rm -f /tmp/minikube-linux-amd64
}
minikube version
k() { minikube kubectl -- "$@"; }
minikube status >/dev/null 2>&1 || minikube start --driver=docker --cpus=2 --memory=4096
minikube status
k get namespace devops-pg10 >/dev/null 2>&1 || k create namespace devops-pg10
k apply -n devops-pg10 -f deployment.yaml
k apply -n devops-pg10 -f service.yaml
k rollout status -n devops-pg10 deployment/nginx-deployment --timeout=300s
k get nodes
k get -n devops-pg10 pods
k get -n devops-pg10 services
k logs -n devops-pg10 deployment/nginx-deployment --tail=5
k describe -n devops-pg10 deployment nginx-deployment
url=$(minikube service nginx-service -n devops-pg10 --url)
curl -sS --retry 20 --retry-delay 1 --retry-all-errors "$url" 2>/dev/null | grep "<title>"
echo "Program 10 is running at $url"
echo "Remove it with: minikube kubectl -- delete namespace devops-pg10"
echo "Opening the dashboard, press Ctrl+C to stop it"
minikube dashboard
)
