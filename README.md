# Apache2 Monitoring Tests

This repository contains the development and monitoring tests performed on an **Apache2** web server (`apolo.olimpo.test`) hosted on the `mercurio` virtual machine, corresponding to the Web Systems Administration lab (IES Zaidín-Vergeles).

## Practice Objectives

Continuous monitoring of a web server is essential to ensure its stability, performance, and security:
* **Performance optimization:** Detect slow requests and bottlenecks before they impact end users.
* **Security and compliance:** Identify unauthorized access attempts, anomalous patterns, or recurring errors.
* **Downtime prevention:** Anticipate service failures to maintain high availability.
* **Resource management:** Control CPU, memory, and active connection usage.

## Contents and Tools Used

1. **Key System and Service Metrics Analysis:**
   * **Throughput and HTTP status codes:** Analysis using `awk`, `sort`, and `uniq` on access logs.
   * **Active connections:** Inspection of established TCP sockets on port 80 using `ss`.
   * **Resource consumption:** Real-time monitoring of `www-data` user processes via `top`.
   * **Error rates and real-time traffic:** Search for `5xx` status codes with `grep` and dynamic request supervision using `apachetop`.
2. **Log Supervision:**
   * Live tracking of `access.log` and `error.log` files using `tail -f`.
   * Specific error pattern filtering across the request history.
3. **Apache `mod_status` Module:**
   * Enabling the `status` module (`a2enmod status`).
   * Configuring the `<Location "/server-status">` directive restricted to local access within the `apolo.olimpo.test.conf` VirtualHost.
   * Automated querying of internal server metrics (workers, uptime, CPU load, and scoreboard) via `curl`.

## Repository Structure

* `README.md`: General overview, objectives, and summary of the tools used in the practice.
* `DOCUMENTATION.md`: Detailed technical report with executed commands, result analysis, and visual evidence.
* `img/`: Directory intended to store the screenshots for each test.
