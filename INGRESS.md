# Kubernetes Ingress Guide for Sample Node.js Application

This guide covers setting up and using Kubernetes Ingress to expose your Node.js application.

## 📋 Table of Contents

- [What is Ingress?](#what-is-ingress)
- [Prerequisites](#prerequisites)
- [Enable Ingress Controller](#enable-ingress-controller)
- [Ingress Configuration](#ingress-configuration)
- [Deploy Ingress](#deploy-ingress)
- [Access Application](#access-application)
- [Advanced Configurations](#advanced-configurations)
- [Troubleshooting](#troubleshooting)
- [Useful Commands](#useful-commands)

## 🤔 What is Ingress?

Ingress is a Kubernetes resource that manages external access to services in a cluster, typically HTTP/HTTPS. It provides:

- **Load balancing**
- **SSL/TLS termination**
- **Name-based virtual hosting**
- **Path-based routing**

### Ingress vs LoadBalancer vs NodePort

| Type | Use Case | Access |
|------|----------|--------|
| **NodePort** | Development/Testing | `NodeIP:NodePort` |
| **LoadBalancer** | Cloud deployments | External IP (cloud LB) |
| **Ingress** | Production (HTTP/HTTPS) | Domain name with routing |

## 🔧 Prerequisites

- Minikube running
- kubectl installed
- Application deployed (Deployment + Service)
- Ingress controller enabled

## 🚀 Enable Ingress Controller

### For Minikube

```bash
# Enable NGINX Ingress controller
minikube addons enable ingress

# Verify ingress controller is running
kubectl get pods -n ingress-nginx
```

Expected output:
```
NAME                                        READY   STATUS      RESTARTS   AGE
ingress-nginx-admission-create-xxxxx        0/1     Completed   0          2m
ingress-nginx-admission-patch-xxxxx         0/1     Completed   0          2m
ingress-nginx-controller-xxxxx              1/1     Running     0          2m
```

### Check Ingress Controller Status

```bash
# Check if ingress addon is enabled
minikube addons list | grep ingress

# Check ingress controller logs
kubectl logs -n ingress-nginx deployment/ingress-nginx-controller
```

## 📝 Ingress Configuration

### Basic Ingress Resource

```yaml
# filepath: k8/ingress.yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: sample-nodejs-ingress
  namespace: dev
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  rules:
  - host: sample-nodejs.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: sample-nodejs-service
            port:
              number: 80
```

### Ingress Components Explained

- **host**: Domain name for accessing the application
- **path**: URL path for routing
- **pathType**: 
  - `Prefix`: Matches URL path prefix
  - `Exact`: Exact match only
  - `ImplementationSpecific`: Depends on IngressClass
- **backend**: Target service and port
- **annotations**: Additional configurations (NGINX specific)

## 🌐 Deploy Ingress

### 1. Apply Ingress Resource

```bash
kubectl apply -f k8/ingress.yaml
```

### 2. Verify Ingress

```bash
# Check ingress status
kubectl get ingress -n dev

# Describe ingress for details
kubectl describe ingress sample-nodejs-ingress -n dev

# Watch ingress until ADDRESS is assigned
kubectl get ingress -n dev -w
```

Expected output:
```
NAME                     CLASS   HOSTS                   ADDRESS        PORTS   AGE
sample-nodejs-ingress    nginx   sample-nodejs.local     192.168.49.2   80      2m
```

### 3. Configure /etc/hosts

Get Minikube IP:
```bash
minikube ip
```

Add entry to `/etc/hosts`:
```bash
# Replace with your Minikube IP
echo "192.168.49.2 sample-nodejs.local" | sudo tee -a /etc/hosts
```

Or manually edit:
```bash
sudo nano /etc/hosts
```

Add line:
```
192.168.49.2 sample-nodejs.local
```

## 🌍 Access Application

### Using cURL

```bash
curl http://sample-nodejs.local
```

### Using Browser

Open browser and navigate to:
```
http://sample-nodejs.local
```

### Test Without /etc/hosts

```bash
# Use Minikube IP with Host header
curl -H "Host: sample-nodejs.local" http://$(minikube ip)
```

## 🔧 Advanced Configurations

### Multiple Paths (Path-based Routing)

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: sample-nodejs-ingress
  namespace: dev
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /$2
spec:
  rules:
  - host: sample-nodejs.local
    http:
      paths:
      - path: /api(/|$)(.*)
        pathType: Prefix
        backend:
          service:
            name: api-service
            port:
              number: 80
      - path: /web(/|$)(.*)
        pathType: Prefix
        backend:
          service:
            name: web-service
            port:
              number: 80
```

### Multiple Hosts (Name-based Virtual Hosting)

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: multi-host-ingress
  namespace: dev
spec:
  rules:
  - host: app1.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: app1-service
            port:
              number: 80
  - host: app2.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: app2-service
            port:
              number: 80
```

### Default Backend (Catch-all)

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: default-backend-ingress
  namespace: dev
spec:
  defaultBackend:
    service:
      name: default-service
      port:
        number: 80
  rules:
  - host: sample-nodejs.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: sample-nodejs-service
            port:
              number: 80
```

### SSL/TLS Termination

#### 1. Create Self-Signed Certificate

```bash
# Generate certificate
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout tls.key -out tls.crt \
  -subj "/CN=sample-nodejs.local/O=sample-nodejs"

# Create Kubernetes secret
kubectl create secret tls sample-nodejs-tls \
  --cert=tls.crt \
  --key=tls.key \
  -n dev
```

#### 2. Update Ingress with TLS

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: sample-nodejs-ingress
  namespace: dev
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
    nginx.ingress.kubernetes.io/ssl-redirect: "true"
spec:
  tls:
  - hosts:
    - sample-nodejs.local
    secretName: sample-nodejs-tls
  rules:
  - host: sample-nodejs.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: sample-nodejs-service
            port:
              number: 80
```

Access via HTTPS:
```bash
curl -k https://sample-nodejs.local
```

### Common Annotations

```yaml
annotations:
  # Rewrite target URL
  nginx.ingress.kubernetes.io/rewrite-target: /

  # Enable SSL redirect
  nginx.ingress.kubernetes.io/ssl-redirect: "true"

  # Force SSL redirect
  nginx.ingress.kubernetes.io/force-ssl-redirect: "true"

  # Custom timeout
  nginx.ingress.kubernetes.io/proxy-connect-timeout: "60"
  nginx.ingress.kubernetes.io/proxy-send-timeout: "60"
  nginx.ingress.kubernetes.io/proxy-read-timeout: "60"

  # Rate limiting
  nginx.ingress.kubernetes.io/limit-rps: "10"

  # CORS
  nginx.ingress.kubernetes.io/enable-cors: "true"
  nginx.ingress.kubernetes.io/cors-allow-origin: "*"

  # Custom headers
  nginx.ingress.kubernetes.io/configuration-snippet: |
    more_set_headers "X-Custom-Header: value";
```

## 🐛 Troubleshooting

### Issue: Ingress ADDRESS shows blank

**Check:**
```bash
kubectl get pods -n ingress-nginx
```

**Solution:**
```bash
# Restart ingress controller
kubectl rollout restart deployment ingress-nginx-controller -n ingress-nginx

# Or disable and re-enable
minikube addons disable ingress
minikube addons enable ingress
```

### Issue: 404 Not Found

**Check service exists:**
```bash
kubectl get svc -n dev
```

**Verify ingress rules:**
```bash
kubectl describe ingress sample-nodejs-ingress -n dev
```

**Check backend service:**
```bash
kubectl get endpoints sample-nodejs-service -n dev
```

### Issue: Host not resolving

**Verify /etc/hosts:**
```bash
cat /etc/hosts | grep sample-nodejs.local
```

**Test with IP:**
```bash
curl -H "Host: sample-nodejs.local" http://$(minikube ip)
```

### Issue: SSL certificate errors

**Check TLS secret:**
```bash
kubectl get secret sample-nodejs-tls -n dev
kubectl describe secret sample-nodejs-tls -n dev
```

**Verify certificate:**
```bash
kubectl get secret sample-nodejs-tls -n dev -o jsonpath='{.data.tls\.crt}' | base64 -d | openssl x509 -text -noout
```

### Issue: Ingress controller not working

**Check logs:**
```bash
kubectl logs -n ingress-nginx deployment/ingress-nginx-controller
```

**Check events:**
```bash
kubectl get events -n ingress-nginx --sort-by='.lastTimestamp'
```

## 🛠️ Useful Commands

### Ingress Management

```bash
# List all ingresses
kubectl get ingress --all-namespaces

# Get ingress in specific namespace
kubectl get ingress -n dev

# Describe ingress
kubectl describe ingress sample-nodejs-ingress -n dev

# Edit ingress
kubectl edit ingress sample-nodejs-ingress -n dev

# Delete ingress
kubectl delete ingress sample-nodejs-ingress -n dev

# Watch ingress changes
kubectl get ingress -n dev -w

# Get ingress YAML
kubectl get ingress sample-nodejs-ingress -n dev -o yaml
```

### Ingress Controller

```bash
# Check ingress controller status
kubectl get pods -n ingress-nginx

# View controller logs
kubectl logs -n ingress-nginx deployment/ingress-nginx-controller

# Follow controller logs
kubectl logs -f -n ingress-nginx deployment/ingress-nginx-controller

# Restart ingress controller
kubectl rollout restart deployment/ingress-nginx-controller -n ingress-nginx

# Check ingress class
kubectl get ingressclass
```

### Debug Ingress

```bash
# Check ingress rules
kubectl get ingress sample-nodejs-ingress -n dev -o jsonpath='{.spec.rules}'

# Check ingress backend
kubectl get ingress sample-nodejs-ingress -n dev -o jsonpath='{.spec.rules[0].http.paths[0].backend}'

# Test ingress with verbose output
curl -v http://sample-nodejs.local

# Test with specific host header
curl -H "Host: sample-nodejs.local" http://$(minikube ip) -v
```

### TLS/SSL Management

```bash
# List secrets
kubectl get secrets -n dev

# Describe TLS secret
kubectl describe secret sample-nodejs-tls -n dev

# Delete TLS secret
kubectl delete secret sample-nodejs-tls -n dev

# View certificate details
kubectl get secret sample-nodejs-tls -n dev -o jsonpath='{.data.tls\.crt}' | base64 -d | openssl x509 -text -noout
```

## 📊 Complete Deployment Example

```bash
# 1. Enable ingress
minikube addons enable ingress

# 2. Deploy application
kubectl apply -f k8/namespace.yaml
kubectl apply -f k8/deployment.yaml
kubectl apply -f k8/service.yaml

# 3. Deploy ingress
kubectl apply -f k8/ingress.yaml

# 4. Add to /etc/hosts
echo "$(minikube ip) sample-nodejs.local" | sudo tee -a /etc/hosts

# 5. Test
curl http://sample-nodejs.local
```

## 🔄 Update Ingress

### Change Host

```bash
# Edit ingress
kubectl edit ingress sample-nodejs-ingress -n dev

# Update /etc/hosts
sudo nano /etc/hosts
```

### Add New Path

```bash
# Edit YAML file
nano k8/ingress.yaml

# Apply changes
kubectl apply -f k8/ingress.yaml
```

## 🧹 Cleanup

```bash
# Delete ingress
kubectl delete -f k8/ingress.yaml

# Remove from /etc/hosts
sudo sed -i '/sample-nodejs.local/d' /etc/hosts

# Disable ingress addon (optional)
minikube addons disable ingress
```

## 📚 Best Practices

1. **Use specific hostnames** instead of wildcards for security
2. **Enable TLS/SSL** for production environments
3. **Set resource limits** on ingress controller
4. **Use annotations** for fine-tuned control
5. **Monitor ingress logs** regularly
6. **Use path-based routing** for microservices
7. **Implement rate limiting** to prevent abuse
8. **Set proper timeouts** based on application needs

## 🔗 Additional Resources

- [Kubernetes Ingress Documentation](https://kubernetes.io/docs/concepts/services-networking/ingress/)
- [NGINX Ingress Controller](https://kubernetes.github.io/ingress-nginx/)
- [Ingress Annotations](https://kubernetes.github.io/ingress-nginx/user-guide/nginx-configuration/annotations/)

---

**Happy Routing! 🚀**