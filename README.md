# Deployment & Visualization Flow

## Step 1: Bootstrapping the Stack

Execute the following commands from your root project directory:

```bash
# Build the application layer and lift the architecture containers simultaneously
docker compose up --build -d

# Check operational states of components
docker compose ps
```

## Step 2: Generate Traffic Load

Use curl commands to trigger execution workloads and populate your monitoring tools with data:

```bash
# Execute these a few times to create CPU cycles and memory allocations
curl http://localhost:8080/api/v1/work
curl http://localhost:8080/api/v1/allocate
```

## Step 3: Wire Grafana Data Providers

1. Open your web browser and navigate to **http://localhost:3000**.

2. Authenticate using the default credentials (Username: `admin`, Password: `admin`). Follow the prompt to change the default password.

3. Select **Connections** > **Data Sources** > **Add data source**.

4. Choose **Prometheus**.

5. Input the bridge communication connection URL: `http://prometheus:9090` and select **Save & Test**.

## Step 4: Import Prebuilt Production Dashboards

Instead of manually configuring charts from scratch, you can import industry-standard dashboard IDs directly into Grafana:

- **JVM & Spring Boot Metrics Dashboard**: Go to **Dashboards** > **New** > **Import**. Enter Dashboard ID `4701` or `14370` (JVM Micrometer Dashboard) and select your Prometheus data source. This will display instant, production-grade tracking for Heap usage, Garbage Collection pause times, thread states, and system class loading metrics.

- **Docker Container Infrastructure Dashboard**: Import Dashboard ID `11600` or `14282`. This wires up cAdvisor metrics instantly, providing ready-to-use visuals for CPU utilization percentages, container memory footprints, storage disk I/O speeds, and network interface drops.

## Operational Checklist for Production

- **Scrape Interval Trade-offs**: The 5s configuration used here provides highly responsive updates during testing. For high-scale production systems, increase this interval to 15s or 30s to prevent Prometheus from consuming excessive storage and network resources.

- **Security Adjustments**: Do not expose Prometheus (9090) or cAdvisor (8081) directly to the public internet via the ports: block in your production configuration. Instead, restrict access to an internal VPN or protect them with reverse proxy basic authentication.
