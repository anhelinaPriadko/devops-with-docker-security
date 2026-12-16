# Exercise 3.11 – Kubernetes

This diagram illustrates a Kubernetes cluster consisting of three host machines and running two applications, Campus Guide and Room Finder.

```mermaid
flowchart TB

    PC["My own computer<br/>kubectl"]
    Internet["Internet user<br/>Web browser"]

    subgraph Cluster["Kubernetes Cluster"]

        subgraph Control["Host 1 – Control Plane"]
            API["kube-apiserver"]
            Scheduler["kube-scheduler"]
            Controller["Controller Manager"]
            ETCD[("etcd")]

            API <--> ETCD
            Scheduler <--> API
            Controller <--> API
        end

        WebService["Service – LoadBalancer<br/>Campus Guide<br/>Port 80"]
        APIService["Service – ClusterIP<br/>Room Finder<br/>Port 80"]

        subgraph Worker1["Host 2 – Worker Node"]
            Kubelet1["kubelet"]

            subgraph Pod1["Pod – Campus Guide"]
                Web["Container<br/>Web application<br/>Port 5001"]
            end

            Kubelet1 -.-> Pod1
        end

        subgraph Worker2["Host 3 – Worker Node"]
            Kubelet2["kubelet"]

            subgraph Pod2["Pod – Room Finder"]
                Backend["Container<br/>API application<br/>Port 8080"]
                Volume[("Volume<br/>Room data")]

                Backend --> Volume
            end

            Kubelet2 -.-> Pod2
        end

        API -.->|Pod assignments| Kubelet1
        API -.->|Pod assignments| Kubelet2

        WebService -->|HTTP| Web
        Web -->|Internal HTTP request| APIService
        APIService -->|HTTP| Backend
    end

    PC -->|kubectl apply -f deployment.yaml| API
    Internet -->|HTTP GET /rooms| WebService

    style Cluster fill:#edf4ff,stroke:#2563eb,color:#111827
    style Control fill:#dbeafe,stroke:#2563eb,color:#111827
    style Worker1 fill:#dcfce7,stroke:#16a34a,color:#111827
    style Worker2 fill:#dcfce7,stroke:#16a34a,color:#111827
    style Pod1 fill:#ffffff,stroke:#059669,color:#111827
    style Pod2 fill:#ffffff,stroke:#059669,color:#111827
```

## Deployment process

The developer uses kubectl to submit a deployment configuration to the Kubernetes API server.

The API server stores the cluster state in etcd. The controller manager maintains the desired state, while the scheduler selects suitable worker nodes for newly created Pods.

The kubelet on each worker node ensures that the assigned containers are running.

## HTTP request flow

1. An Internet user sends an HTTP request to the Campus Guide application.
2. The LoadBalancer Service forwards the request to the frontend Pod.
3. The web application sends an internal HTTP request to the Room Finder Service.
4. The ClusterIP Service forwards the request to the backend Pod.
5. The backend application reads the required room information from its mounted Volume and returns the response.

## Kubernetes components

- Cluster – a group of machines managed by Kubernetes.
- Node – a host machine participating in the cluster.
- Pod – the smallest deployable unit in Kubernetes.
- Container – an isolated environment running an application.
- Service – a stable network endpoint providing access to Pods.
- Volume – storage mounted into a container.
- Control Plane – components responsible for managing the cluster.
