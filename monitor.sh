#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
#add date and time
TIMESTAMP=$(date '+%Y-%m-%d %H-%M-%S')
#load config.conf file
source "$SCRIPT_DIR/config.conf"
#to convert the relative config paths into paths based on the actual project location
LOGS_DIR="$SCRIPT_DIR/$LOG_PATH"
REPORT_DIR="$SCRIPT_DIR/$REPORT_PATH"
BACKUP_DIR="$SCRIPT_DIR/$BACKUP_PATH"
mkdir -p "$LOGS_DIR" "$REPORT_DIR" "$BACKUP_DIR"
#System Information
CURRENT_USER=$(whoami)
DATE=$(date '+%Y-%m-%d %H-%M-%S')
HOST_NAME=$(hostname)
UP_TIME=$(uptime -p)
OS_VERSION=$(cat /etc/os-release | grep '^PRETTY_NAME=' /etc/os-release | sed 's/^PRETTY_NAME="//; s/"$//')
#CPU Monitoring
#CPU_USAGE=$(top -bn1 | grep "Cpu" | awk '{print 100-$8}')
CPU_LINE=$(top -bn1 | grep "Cpu")
#CPU_USAGE=$(top -bn1 | grep "Cpu" | sed 's/.*,\([0-9.]*\) id,.*/\1/' | awk '{print 100-$1}')
#CPU_USAGE=$(top -bn1 | grep "Cpu" | grep -o '[0-9.]* id' | awk '{print "IDLE_VALUE=" $1; print "CPU_USAGE=" 100-$1}')
CPU_USAGE=$(top -bn1 | grep "Cpu" | grep -o '[0-9.]* id' | awk '{print 100-$1}')
#Display Information
echo "Linux System Monitoring Tool"
echo "....."
echo "Current_user:$CURRENT_USER"
echo "Date:$DATE"
echo "HostName:$HOST_NAME"
echo "UpTime:$UP_TIME"
echo "OS-Version:$OS_VERSION"
echo 
echo "---CPU MONITORING---"
echo "CPU Usage= $CPU_USAGE%"
RESULT=$(echo "$CPU_USAGE > $CPU_THRESHOLD" |bc)
if [ $RESULT -eq 1 ]
then 
  echo "ALERT!!!:( CPU USAGE HAS EXCEEDED THE THRESHOLD LIMIT"
  echo "[$TIMESTAMP] ALERT!!: CPU usage $CPU_USAGE% exceeded threshold $CPU_THRESHOLD%" >> "$LOGS_DIR/alerts.log"
else 
  echo "EVERYTHING LOOKS GOOD HERE :) CPU USAGE IS IN THRESHOLD LIMIT"
  echo "[$TIMESTAMP] CPU usage $CPU_USAGE% -OK" >> "$LOGS_DIR/monitor.log"
fi
#Memory Monitoring
TOTAL_MEMORY=$(free | grep 'Mem' | awk '{print $2}')
USED_MEMORY=$(free | grep 'Mem' | awk '{print $3}')
echo "..."
echo "---MEMORY MONITORING---"
MEMORY_USAGE=$((($USED_MEMORY * 100) / $TOTAL_MEMORY))
#RESULT=$( MEMORY_USAGE -ge MEMORY_THRESHOLD | bc)(incase if number is in decimal)
echo "Memory Usage = $MEMORY_USAGE%"
if [  $MEMORY_USAGE -gt $MEMORY_THRESHOLD ]
then 
echo "ALERT!!!!!:( MEMORY USAGE HAS EXCEEDED THE THRESHOLD LIMIT "
echo "[$TIMESTAMP] ALERT!!: Memory usage $MEMORY_USAGE% exceeded threshold $MEMORY_THRESHOLD%" >> "$LOGS_DIR/alerts.log"
else
   echo "EVERYTHING LOOKS GOOD HERE!!:) MEMORY USAGE IS IN THRESHOLD LIMIT"
   echo "[$TIMESTAMP] Memory usage $MEMORY_USAGE% -OK" >> "$LOGS_DIR/monitor.log"
fi 
#Disk Monitoring
DISK_USAGE=$(df -h | grep '/$' | awk '{print $5}' | sed 's/%//')
echo "..."
echo "---DISK MONITORING---"
echo "DISK USAGE = $DISK_USAGE%"
if [ $DISK_USAGE -gt $DISK_THRESHOLD ]
then 
  echo "ALERT!!!:( DISK USAGE HAS EXCEEDED THE THRESHOLD LIMIT"
  echo "[$TIMESTAMP] ALERT!!: Disk usage $DISK_USAGE% exceeded threshold $DISK_THRESHOLD%" >> "$LOGS_DIR/alerts.log"
else 
  echo "EVERYTHING LOOKS GOOD HERE!!:) DISK USAGE IS IN LIMIT."
  echo "[$TIMESTAMP] Disk usage $DISK_USAGE% -OK" >> "$LOGS_DIR/monitor.log"
fi
# Network Monitoring
IP_ADDRESS=$(ip addr | grep 'eth0' | grep 'inet' | awk '{print $2}' | awk -F'/' '{print $1}') 
NETWORK_STATUS=$(ip addr | grep 'eth0' |awk '{print $9 }') 
echo "..." 
echo "---NETWORK MONITORING---" 
NETWORK_INTERFACE=$(ip route | awk '/default/ {print $5}') 
echo "Network Interface =$NETWORK_INTERFACE" 
IP_Address=$(ip -4 addr show "$NETWORK_INTERFACE" | awk '/inet / {print $2}' | cut -d/ -f1) 
echo "IP_ADDRESS=$IP_ADDRESS" 
echo "NETWORK_STATUS=$NETWORK_STATUS" 
TCP_LISTENING_PORTS=$(ss -tln | awk 'NR>1 {print $4}') 
echo "TCP Listening Ports" 
echo "$TCP_LISTENING_PORTS" 
UDP_LISTENING_PORTS=$(ss -uln | awk 'NR>1 {print $4}') 
echo "UDP Listening Ports" 
echo "$UDP_LISTENING_PORTS" 
TCP_PORT_NUMBERS=$(ss -tln | awk 'NR>1 {print $4}' | awk -F : '{print $NF}') 
echo "TCP Port Numbers:$TCP_PORT_NUMBERS" 
UDP_PORT_NUMBERS=$(ss -uln | awk 'NR>1 {print $4}' | awk -F : '{print $NF}') 
echo "UDP Port Numbers:$UDP_PORT_NUMBERS" 
TCP_LISTENING_COUNT=$(ss -tln | awk 'NR>1 {count++} END {print count +0}') 
echo "TCP Listening Count:$TCP_LISTENING_COUNT" 
UDP_LISTENING_COUNT=$(ss -uln | awk 'NR>1 {count++} END {print count +0}') 
echo "UDP Listening Count:$UDP_LISTENING_COUNT" 
if ping -c 1 "$PING_HOST" >/dev/null 2>&1 
then 
echo "NETWORK CONNECTED" 
echo "[$TIMESTAMP] Network Status $NETWORK_STATUS -OK" >> "$LOGS_DIR/monitor.log" 
else 
echo "NETWORK NOT CONNECTED" 
echo "[$TIMESTAMP] ALERT!!: Network Status $NETWORK_STATUS is down " >> "$LOGS_DIR/alerts.log" 
fi
# Process Analysis
echo "..."
echo "---Process Analysis---"
ps aux > /tmp/process_snapshot.txt
Total_Number_of_Running_process=$(ps aux | tail -n +2 | wc -l )
echo "Total Running process:$Total_Number_of_Running_process"
Top_5_CPU_consuming_process=$(awk 'NR>1 {print $1, $2, $3, $4, $10, $11}' /tmp/process_snapshot.txt | sort -k3,3nr | head -n 5)
echo "Top 5 CPU consuming process :$Top_5_CPU_consuming_process"
Highest_CPU_Process=$(awk 'NR>1 {print $1, $2, $3, $4, $10, $11}' /tmp/process_snapshot.txt | sort -k3,3nr | head -n 1)
echo "Highest CPU consuming process :$Highest_CPU_Process"
Top_5_Memory_consuming_processes=$(awk 'NR>1 {print $1, $2, $3, $4, $10, $11}' /tmp/process_snapshot.txt | sort -k4,4nr |
head -n 5)
echo "Top 5 Memory consuming processes :$Top_5_Memory_consuming_processes"
Highest_Memory_Process=$(awk 'NR>1 {print $1, $2, $3, $4, $10, $11}' /tmp/process_snapshot.txt | sort -k4,4nr | head -n 1)
echo "Highest Memory consuming process :$Highest_Memory_Process"
Highest_CPU_Value=$(awk 'NR>1 {print $1, $2, $3, $4, $10, $11}' /tmp/process_snapshot.txt | sort -k3,3nr | head -n 1 | awk '{print $3 }')
echo "Highest CPU Value:$Highest_CPU_Value"
Highest_Memory_Value=$(awk 'NR>1 {print $1, $2, $3, $4, $10, $11}' /tmp/process_snapshot.txt | sort -k4,4nr | head -n 1 | awk '{print $4}')
echo "Highest Memory Value:$Highest_Memory_Value"
echo "--- PROCESS RESOURCE ALERTS ---"
#High-CPU Process Detection
CPU_PROCESS_ALERT=$(echo "$Highest_CPU_Value > $PROCESS_CPU_THRESHOLD" | bc)
if [ $CPU_PROCESS_ALERT -eq  1 ]
then 
echo "ALERT!!!:( HIGHEST CPU PROCESS USAGE HAS EXCEEDED THE THRESHOLD LIMIT"
echo "[$TIMESTAMP] ALERT!!CPU Process Usage has exceeded $PROCESS_CPU_THRESHOLD" >> "$LOGS_DIR/alerts.log"
else
echo "EVERYTHING LOOKS GOOD HERE!!:) HIGHEST CPU PROCESS USAGE IS IN LIMIT"
echo "[$TIMESTAMP] Highest CPU Process usage $Highest_CPU_Process% -OK" >> "$LOGS_DIR/monitor.log"
fi
#High-Memory Process Detection
Memory_PROCESS_ALERT=$(echo "$Highest_Memory_Value > $PROCESS_MEMORY_THRESHOLD" | bc)
if [ $Memory_PROCESS_ALERT -eq 1 ]
then
echo "ALERT!!!:( HIGHEST MEMORY PROCESS USAGE HAS EXCEEDED THE THRESHOLD LIMIT"
echo "[$TIMESTAMP] ALERT!!Memory Process Usage has exceeded $PROCESS_MEMORY_THRESHOLD" >> $"LOGS_DIR/alerts.log"
else
echo "EVERYTHING LOOKS GOOD HERE!!:) HIGHEST MEMORY PROCESS USAGE IS IN LIMIT"
echo "[$TIMESTAMP] Highest Memory Process usage $Highest_Memory_Process% -OK" >> "$LOGS_DIR/monitor.log"
fi
"$SCRIPT_DIR/log_analyzer.sh"

