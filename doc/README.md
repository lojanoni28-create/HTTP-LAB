# Technical Documentation: Apache2 Monitoring Tests

This document details the tests performed on the `mercurio` server to monitor the `apolo.olimpo.test` virtual host, along with the results obtained in each section.

> **Note on images:** Save your screenshots inside a folder named `img/` using the indicated filenames (or update the paths inside the parentheses to match your actual filenames) so they render properly on GitHub.

## 1. Key Monitoring Metrics

### 1.1. Request Throughput and HTTP Status Codes

To determine which HTTP response codes the server is returning and in what proportion, the ninth field of the access log is parsed:

```
sudo awk '{print $9}' /var/log/apache2/apolo.olimpo.test.access.log | sort | uniq -c | sort -nr | head -10
```

* **Observed result:** `1` response with status code `404` (corresponding to the browser's automatic `/favicon.ico` request) and `1` response with status code `200` (successful request to the root `/`) are recorded.

<img width="1108" height="98" alt="Screenshot 2026-12-08 200335" src="https://github.com/user-attachments/assets/4436bdc4-08b2-4fbd-a8fd-2407c0b86502" />

### 1.2. Active Connections

To count how many TCP connections are currently established on port 80:

```
sudo ss -tan state established '( sport = :80 or dport = :80 )' | tail -n +2 | wc -l
```

* **Observed result:** The command returns `0`, indicating that there are no active HTTP sessions held with clients at the exact moment of the query.

<img width="1109" height="68" alt="Screenshot 2026-12-08 200404" src="https://github.com/user-attachments/assets/1ea2230a-c10a-490c-b6fc-699aa1b45543" />

### 1.3. CPU and Memory Usage by Apache

To monitor in real time the resources consumed exclusively by the web server processes (running under the `www-data` user):

```
top -u www-data
```

* **Observed result:** Active `apache2` processes (PID 3055 and 3056) and `htcacheclean` (PID 2456) are displayed, showing `0.0%` CPU usage while idle and memory consumption between `1.8%` and `2.3%`.

<img width="1116" height="611" alt="Screenshot 2026-12-08 200420" src="https://github.com/user-attachments/assets/555495e6-6514-42e7-b1bd-0741fd5d30ba" />

### 1.4. Server Error Count (5xx)

To check whether any internal server errors (`500`–`599`) have occurred in the access log:

```
sudo grep " 5[0-9][0-9] " /var/log/apache2/apolo.olimpo.test.access.log | wc -l
```

* **Observed result:** The counter outputs `1` match (due to the string `549`, which corresponds to the response byte size of `/favicon.ico` rather than an HTTP status code, as verified in section 2.3).

<img width="1105" height="61" alt="Screenshot 2026-12-08 200451" src="https://github.com/user-attachments/assets/a7ec02e4-db49-48fc-9750-d18677e48737" />

### 1.5. Real-Time Traffic Monitoring with `apachetop`

To observe live statistics of requests per second, bandwidth usage, and response code distribution:

```
apachetop -f /var/log/apache2/apolo.olimpo.test.access.log
```

* **Observed result:** The interactive `apachetop` dashboard displays cumulative counters (`All`) and per-interval metrics (`R 1s`) broken down by `2xx`, `3xx`, `4xx`, and `5xx` status codes.

<img width="1127" height="635" alt="Screenshot 2026-12-08 200601" src="https://github.com/user-attachments/assets/828a7543-da84-4619-83a7-ba6cea9e9ee2" />

## 2. Apache Log Supervision

### 2.1. Real-Time Access Log (`access.log`)

Using `tail -f`, incoming requests to the VirtualHost are monitored live:

```
sudo tail -f /var/log/apache2/apolo.olimpo.test.access.log
```

* **Observed result:** Two entries originating from the host IP `192.168.57.1` using the Opera browser are visible: a `GET / HTTP/1.1` request with status `200` (307 bytes) and a `GET /favicon.ico HTTP/1.1` request with status `404` (549 bytes).

<img width="1109" height="133" alt="Screenshot 2026-12-08 201253" src="https://github.com/user-attachments/assets/00f339f2-dc06-46fe-82a6-a04bc0ab81f4" />

### 2.2. Real-Time Error Log (`error.log`)

Similarly, the site-specific error log file is monitored:

```
sudo tail -f /var/log/apache2/apolo.olimpo.test.error.log
```

* **Observed result:** The log remains empty, confirming that there are no configuration errors or runtime failures in Apache.

<img width="1104" height="73" alt="Screenshot 2026-12-08 201317" src="https://github.com/user-attachments/assets/b78e87fd-77e1-4212-a5a3-48697b11672d" />

### 2.3. Pattern Filtering with `grep`

When running the search for strings matching `5[0-9][0-9]` on the access log:

```
sudo grep " 5[0-9][0-9] " /var/log/apache2/apolo.olimpo.test.access.log
```

* **Observed result:** The log line for the `/favicon.ico` request is returned. Even though the HTTP status code was `404`, the pattern matches the response size field (`549` bytes), highlighting the importance of inspecting the full log entry or using `awk '{print $9}'` to strictly isolate the status code.

<img width="1108" height="99" alt="Screenshot 2026-12-08 201341" src="https://github.com/user-attachments/assets/7733086d-8fb9-4cfd-a9a7-db1460731618" />

## 3. Configuration and Testing of the `status` Module

### 3.1. Enabling and Configuring the Module

1. The Apache `status` module is enabled:
   ```
   sudo a2enmod status
   ```
2. The `<Location "/server-status">` directive is added inside `/etc/apache2/sites-available/apolo.olimpo.test.conf` with the `Require local` restriction, and the service is restarted (`sudo systemctl restart apache2`).

### 3.2. Troubleshooting (Local DNS Resolution)

When performing the initial check from the `mercurio` machine itself, `curl` returns a name resolution error because it cannot resolve the `apolo.olimpo.test` host:

```
curl http://apolo.olimpo.test/server-status?auto
```

* **Issue:** `curl: (6) Could not resolve host: apolo.olimpo.test`.
* **Solution applied:** The corresponding entry is added to `/etc/hosts` (`127.0.0.1 apolo.olimpo.test`) to enable local domain resolution.

<img width="722" height="123" alt="Screenshot 2026-12-08 201706" src="https://github.com/user-attachments/assets/050eea9f-873b-4330-9829-e975d83d59e0" />

### 3.3. Final Verification of `server-status`

Once local name resolution is configured, the automated query to the status endpoint is repeated:

```
curl http://apolo.olimpo.test/server-status?auto
```

* **Observed result:** Apache responds properly, displaying internal server metrics (`Apache/2.4.71 (Debian)`, MPM `event`), uptime (`ServerUptime`), system load (`Load1: 0.01`), requests per second (`ReqPerSec`), worker states (`BusyWorkers: 1`, `IdleWorkers: 49`), and the visual process map (`Scoreboard`).

<img width="1658" height="760" alt="Screenshot 2026-12-08 201831" src="https://github.com/user-attachments/assets/2ea06504-b44b-4614-81f3-4271128c441d" />
