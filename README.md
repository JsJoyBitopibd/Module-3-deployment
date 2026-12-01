# Module 14 – Dockerize, Push to Docker Hub & Deploy on Kubernetes

**Author:** Joyanta Sarker Joy · Mastering DevOps – Batch 13 · December 2026

This repository is my Module 14 assignment. A small Node.js / Express app is packaged into a Docker image,
pushed to Docker Hub, and deployed to the `production` namespace of a single-node Kubernetes cluster
(kubeadm) running on AWS EC2.

| Item | Link / value |
|---|---|
| Docker Hub image | [joyantasarkerjoy/module-3-deployment](https://hub.docker.com/r/joyantasarkerjoy/module-3-deployment) – tags `v1`, `latest` |
| Assignment book (PDF) | [docs/Module14_Assignment_Joyanta_Sarker_Joy.pdf](docs/Module14_Assignment_Joyanta_Sarker_Joy.pdf) |
| Screenshots | [docs/screenshots/](docs/screenshots/) |
| Original app | [roy35-909/Module-3-deployment](https://github.com/roy35-909/Module-3-deployment) |

![Architecture overview](docs/diagrams/architecture-overview.png)

## What I added

| File | Purpose |
|---|---|
| `Dockerfile` | Production image: `node:22-alpine`, `npm ci --omit=dev`, non-root `node` user, `HEALTHCHECK` on `/api`, port 5000 |
| `.dockerignore` | Keeps `node_modules`, `.git`, tests, docs and secrets out of the image (build context ≈ 82 kB) |
| `k8s/namespace.yaml` | `production` namespace |
| `k8s/deployment.yaml` | 2 replicas of `joyantasarkerjoy/module-3-deployment:v1`, readiness/liveness probes, resource requests/limits, non-root security context |
| `k8s/service.yaml` | NodePort Service: port 80 → container 5000, exposed on node port **30080** |
| `docs/` | Assignment book, diagrams and all screenshots |

## The application

Express server (`src/server.js`) on port **5000**:

- `GET /` – HTML page (`src/public/index.html`)
- `GET /api` – `{"message":"Hello World changes"}`

## 1. Build and test locally

```bash
docker build -t module3-app:v1 .
docker run -d --name module3-test -p 5000:5000 module3-app:v1
curl http://localhost:5000/api
docker rm -f module3-test
```

## 2. Push to Docker Hub

```bash
docker login -u joyantasarkerjoy
docker tag module3-app:v1 joyantasarkerjoy/module-3-deployment:v1
docker tag module3-app:v1 joyantasarkerjoy/module-3-deployment:latest
docker push joyantasarkerjoy/module-3-deployment:v1
docker push joyantasarkerjoy/module-3-deployment:latest
```

## 3. Cluster used

| Item | Value |
|---|---|
| EC2 | c7i-flex.large (2 vCPU / 4 GiB – same size as t3.medium; t3.medium is not allowed on the AWS Free plan), 20 GiB gp3 |
| OS | Ubuntu 26.04 LTS |
| Runtime | Docker 29.10 + containerd 2.4 (CRI enabled, `SystemdCgroup = true`) |
| Kubernetes | v1.37.3, single node, built with `kubeadm init --pod-network-cidr=10.244.0.0/16` |
| CNI | Flannel |
| Security group | TCP 22, 6443, 30000-32767 |

Full install commands with explanations are in the assignment book (Part E).

## 4. Deploy to the `production` namespace

```bash
git clone https://github.com/JsJoyBitopibd/Module-3-deployment.git
cd Module-3-deployment
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl rollout status deployment/module3-app -n production
```

## 5. Verify

```bash
kubectl get pods -n production -o wide
kubectl get svc -n production
curl http://<EC2-PUBLIC-IP>:30080/api
```

Open `http://<EC2-PUBLIC-IP>:30080` in a browser.

![Request flow](docs/diagrams/request-flow.png)

## Evidence

| Requirement | Screenshot |
|---|---|
| EC2 instance running | [14_ec2_running.png](docs/screenshots/14_ec2_running.png) |
| Docker image pushed | [09_docker_tag_push.png](docs/screenshots/09_docker_tag_push.png), [10_dockerhub_repo.png](docs/screenshots/10_dockerhub_repo.png) |
| Pods running in `production` | [22_pods_running.png](docs/screenshots/22_pods_running.png) |
| App reachable via NodePort | [24_app_ec2_browser.png](docs/screenshots/24_app_ec2_browser.png) |
| Self-healing & scaling (bonus) | [25_self_healing.png](docs/screenshots/25_self_healing.png) |

## Clean-up

```bash
kubectl delete -f k8s/service.yaml -f k8s/deployment.yaml
kubectl delete namespace production
```

Then terminate the EC2 instance and delete the security group and key pair in the AWS console.

---

*Original application by [roy35-909](https://github.com/roy35-909/Module-3-deployment) (run locally with `npm install`, `npm run check` for tests, `npm start`).*
