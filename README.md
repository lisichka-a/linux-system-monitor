# Linux System Monitoring & Log Analysis Automation

A Bash-based toolkit that monitors core system health (CPU, memory, disk,
network, processes) and analyzes web/SSH logs for suspicious activity,
writing reports and timestamped monitoring/alert logs to disk. Built as a
self-directed DevOps learning project, with automated validation via
GitHub Actions.

**Status:** Project 1 of 2 in a two-project resume plan. Project 2
(Linux Backup & Recovery Automation) is in progress separately.

## What it does

### System monitoring (`monitor.sh`)
- CPU, memory, and disk usage against configurable thresholds
- Network interface status, IP address, and listening TCP/UDP ports
- Top CPU- and memory-consuming processes, with threshold alerts
- Writes a timestamped health report and appends to persistent logs
- Invokes the log analyzer as part of each run

### Log analysis (`log_analyzer.sh`)
Analyzes web and SSH auth logs and flags:
- Repeated failed login attempts from the same IP
- Requests to sensitive paths (`/admin`, `/etc/passwd`, `/server-status`, etc.)
- Repeated 404s from a single IP (possible scanning behavior)
- Repeated failed SSH attempts, most-targeted users, and most-targeted invalid usernames
- IPs appearing in both failed and successful login activity
- A rolled-up "suspicious pattern" count as a security summary

## Example output

\`\`\`
--------------------------
   Log Analysis Report
--------------------------
Total Requests: 21
Most active IP : 192.168.1.20

--- HTTP STATUS CODES ---
       8 200
       5 401
       4 403
       3 404

--- LOGIN ANALYSIS ---
Failed Login Attempt : 5
Repeated Failed Login IPs : 192.168.1.20
WARNING: Suspicious repeated login attempts from 192.168.1.20

--- SENSITIVE PATH ANALYSIS ---
WARNING: Suspicious Sensitive Path activity Detected

--- REPEATED 404 ANALYSIS ---
Repeated 404 Requests: 3
Repeated 404 IP : 192.168.1.40

Failed SSH Attempts : 16
Most Failed Login IPs: 198.51.100.23

--------------------------
   Security Summary
--------------------------
Suspicious Pattern Detected: 4
\`\`\`

## Setup

\`\`\`bash
git clone https://github.com/<your-username>/linux-system-monitor.git
cd linux-system-monitor
chmod +x monitor.sh log_analyzer.sh
\`\`\`

Edit \`config.conf\` to set your CPU/memory/disk thresholds and log paths.

## Usage

\`\`\`bash
./monitor.sh          # runs system checks + invokes log analysis
./log_analyzer.sh      # runs log analysis on its own
\`\`\`

Reports are written to \`reports/\`, and ongoing logs/alerts are appended to
\`logs/monitor.log\` and \`logs/alerts.log\`.

## Sample data

\`sample_logs/\` contains synthetic, non-sensitive access and auth logs
(using IANA-reserved documentation IP ranges) so the log analyzer can be
tested and validated in CI without depending on real traffic.

## Continuous Integration

GitHub Actions (\`.github/workflows/bash-ci.yml\`) runs on every push:
- \`bash -n\` syntax validation on both scripts
- ShellCheck static analysis
- A smoke test that runs the log analyzer against the sample logs and
  checks the report is generated correctly
- A smoke test that runs the monitor script and checks stable output
  sections and files are produced (live system metrics like exact CPU %
  are intentionally not asserted on, since they vary by runner)

## Roadmap

- [ ] Structured (CSV/JSON) log output option
- [ ] Alert delivery via Slack/Discord webhook or email
- [ ] Cron/systemd scheduling documentation
- [ ] Docker support
- Project 2: Linux Backup & Recovery Automation (separate repo/project)

## License

MIT
