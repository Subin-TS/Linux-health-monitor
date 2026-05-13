Linux Health Monitoring Automation

A production-level Bash automation project for monitoring Linux system health, generating logs, sending email alerts, and automating scheduled health checks using Cron.

Built using Bash scripting for real-time monitoring of CPU, Memory, Disk, Network, and critical services.

Features
CPU Usage Monitoring
Memory Usage Monitoring
Disk Usage Monitoring
Network Connectivity Check
Service Status Monitoring
Configurable Thresholds
Email Alert Notifications
Colored Terminal Output
Log File Management
Cron Job Automation
Log Rotation Support
Centralized Configuration File
Production-Level Bash Script Structure



Final Project Structure

Project Structure
Linux-health-monitor/
├── config.conf
├── cron.log
├── logs/
│   └── system_health.log
├── monitor.sh
├── README.md
├── .gitignore
└── screenshots/ 

Technologies Used

Bash Scripting
Cron Jobs
Linux System Utilities
Mailutils
Postfix
Logrotate  

Step 1 — Create Project Directory

mkdir linux-health-monitor
cd linux-health-monitor

Step 2 — Create Project Structure
mkdir logs
mkdir screenshots
touch monitor.sh
touch config.conf
touch README.md
touch .gitignore

   
Step 3 — Install Required Packages

Ubuntu:

sudo apt update

sudo apt install bc mailutils postfix logrotate -y

Package Purpose:

Package	   	Purpose
bc	   	Decimal calculations

mailutils	Email alerts
postfix		Mail service
logrotate	Log rotation

Step 4 — Create Configuration File

Open config file:

vim config.conf

Add:

CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80

ADMIN_EMAIL="subin4bsl@gmail.com" 

LOG_FILE="logs/system_health.log"

SERVICES=("ssh" "cron")

Step 5 — Create Production-Level Bash Script

Open script:

vim monitor.sh

#!/bin/bash

Step 6 — Make Script Executable

chmod +x monitor.sh 

Step 7 — Run Script
./monitor.sh

Step 8 — Configure Cron Scheduling

Open cron:

crontab -e
Run Every 2 hours
* */2 * * * /home/subin/Linux-health-monitor/monitor.sh >> /home/subin/Linux-health-monitor/cron.log 2>&1

Verify Cron Jobs
crontab -l

Step 9 — Configure Log Rotation

Create config:

sudo vim /etc/logrotate.d/Linux-health-monitor

Add:

/home/subin/linux-health-monitor/logs/system_health.log {
    daily
    rotate 7
    compress
    missingok
    notifempty
    create 0644 subin subin
}

Step 10 — Add .gitignore

Open:

vim .gitignore

Add:

logs/
*.log 

Step 11 — Initialize Git Repository
git init 

Step 12 — Configure Git
git config --global user.name "Subin-TS"

git config --global user.email "subin4bsl@gmail.com" 

Step 13 — Add Files to Git
git add .
Step 14 — Git Commits
git commit -m "Initial commit - Linux monitoring automation"

Step 15 — Create GitHub Repository

Go to:

GitHub

Create repository:

linux-health-monitor

Make it:

Public
Add description
Add README 

Step 16 — Connect Local Repo to GitHub
git remote add origin https://github.com/Subin-TS/linux-health-monitor.git 

Step 17 — Push to GitHub
git branch -M main

git push -u origin main

