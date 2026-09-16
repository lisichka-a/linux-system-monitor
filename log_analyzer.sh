#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
exec > >(tee "$SCRIPT_DIR/reports/log_report.txt") 2>&1
echo "--------------------------"
echo "   Log Analysis Report  "
echo "--------------------------"
Suspicious_Patterns=0
# Analyze request volume
Total_requests=$(wc -l "$SCRIPT_DIR/sample_logs/access.log" | awk '{print $1}')
echo "Total Requests: $Total_requests"
#Find most active IP
Most_active_IP=$(awk '{print $1}' "$SCRIPT_DIR/sample_logs/access.log" | sort | uniq -c | sort -n | tail -n 1 | awk '{print $2}')
echo "Most active IP : $Most_active_IP"
#Analyze HTTP status codes
echo "--- HTTP STATUS CODES ---"
HTTP_Status_Codes=$(grep '.' "$SCRIPT_DIR/sample_logs/access.log" | awk '{print $9}' | sort |uniq -c )
echo "HTTP status codes: "
echo " $HTTP_Status_Codes"
#Analyze failed logins
echo "--- LOGIN ANALYSIS ---"
Failed_Login_Attempts=$(grep "401" "$SCRIPT_DIR/sample_logs/access.log" | sort | uniq -c | wc -l)
echo "Failed Login Attempt :$Failed_Login_Attempts"
Repeated_Failed_login_IPs=$(grep "401" "$SCRIPT_DIR/sample_logs/access.log" | awk '{print $1}' | sort | uniq -c | awk '{print $2}'  )
echo "Repeated Failed Login IPs :$Repeated_Failed_login_IPs"
if [ $Failed_Login_Attempts -gt 3 ]
then ((Suspicious_Patterns++ ))
echo "WARNING:Suspicious repeated login attempts from $Repeated_Failed_login_IPs"
else
echo "OK"
fi
# Detect sensitive path access
echo "--- SENSITIVE PATH ANALYSIS ---"
Suspicious_Sensitive_Path_Requests=$(grep -E '/etc/passwd|/admin|/admin/config|/server-status' "$SCRIPT_DIR/sample_logs/access.log" | awk '{print $1 , $7, $9}')
echo "Suspicious Sensitive Path Requests:$Suspicious_Sensitive_Path_Requests"
if [ -n "$Suspicious_Sensitive_Path_Requests" ]
then ((Suspicious_Patterns++ ))
echo "WARNING:Suspicious Sensitive Path activity Detected"
else
echo "Ok-no suspicious path activity detected"
fi
# Detect repeated 404 requests
echo "--- REPEATED 404 ANALYSIS ---"
Repeated_404_IP=$(grep '404' "$SCRIPT_DIR/sample_logs/access.log" | awk '{print $1}' | sort | uniq -c | awk '{print $2}')
Repeated_404_Count=$(grep '404' "$SCRIPT_DIR/sample_logs/access.log" | awk '{print $1}' | sort | uniq -c | awk '{print $1}')
echo "Repeated 404 Requests:$Repeated_404_Count"
echo "Repeated 404 IP : $Repeated_404_IP"
if [ $Repeated_404_Count -ge 3 ]
then ((Suspicious_Patterns++ ))
echo "WARNING: Suspicious repeated 404 requests from $Repeated_404_IP "
else
echo "Ok-no suspicious path activity detected"
fi
#Authorization 
Failed_SSH_Attempts=$(grep "Failed password" "$SCRIPT_DIR/sample_logs/auth.log" | sort | uniq -c | wc -l)  
echo "Failed SSH Attempts : $Failed_SSH_Attempts" 
Most_Failed_Login_IP=$(grep "Failed password" "$SCRIPT_DIR/sample_logs/auth.log" | awk '{for (i=1; i<=NF; i++) if ($i=="from") print $(i+1)}' | sort |uniq -c | sort -n | tail -n 1 | awk '{print $2}')  
echo "Most Failed Login IPs:$Most_Failed_Login_IP" 
Most_Failed_Login_Count=$(grep "Failed password" "$SCRIPT_DIR/sample_logs/auth.log" | awk '{for (i=1; i<=NF; i++) if ($i=="from") print $(i+1)}' | sort | uniq -c | sort -n |tail -n 1 | awk '{print $1}') 
echo "Most Failed Login Count:$Most_Failed_Login_Count"
#Suspicious IPs
if [ $Most_Failed_Login_Count -gt 3 ]
then  ((Suspicious_Patterns++ ))
echo "WARNING: Suspicious Activity Detected from $Most_Failed_Login_IP"
else 
echo "Ok-no suspicious path activity detected"
fi
Most_Targeted_User=$(grep "Failed password" "$SCRIPT_DIR/sample_logs/auth.log" | awk '{
    for (i=1; i<=NF; i++)
        if ($i=="for") {
            if ($(i+1)=="invalid")
                print $(i+3)
            else
                print $(i+1)
        }
}' | sort | uniq -c | sort -n | tail -n 1 | awk '{print $2}')
echo "Most Targeted User : $Most_Targeted_User"
Most_Targeted_Invalid_User=$(grep 'Failed password for invalid user' "$SCRIPT_DIR/sample_logs/auth.log" | awk '{
    for (i=1; i<=NF; i++)
        if ($i=="for") {
            if ($(i+1)=="invalid")
                print $(i+3)
            else
                print $(i+1)
        }
}' | sort | uniq -c | sort -n | tail -n 1 | awk '{print $2}')
echo "Most Targeted Invalid User =$Most_Targeted_Invalid_User"
Invalid_user_Attempts=$(grep 'Failed password for invalid user' "$SCRIPT_DIR/sample_logs/auth.log" | awk '{
    for (i=1; i<=NF; i++)
        if ($i=="for") {
            if ($(i+1)=="invalid")
                print $(i+3)
            else
                print $(i+1)
        }
}' | sort | uniq -c | sort -n | tail -n 1 | awk '{print $1}')
echo "Attempts:$Invalid_user_Attempts"
#Successful SSH login
Successful_SSH_Logins=$(grep "Accepted" "$SCRIPT_DIR/sample_logs/auth.log" |awk '{
    for (i=1; i<=NF; i++)
        if ($i=="from") {
            if ($(i+1)=="invalid")
                print $(i+3)
            else
                print $(i+1)
        }
}' | wc -l)
echo "Successful SSH Logins :$Successful_SSH_Logins"
Successful_Login_IPs=$(grep "Accepted" "$SCRIPT_DIR/sample_logs/auth.log" |awk '{
    for (i=1; i<=NF; i++)
        if ($i=="from") {
            if ($(i+1)=="invalid")
                print $(i+3)
            else
                print $(i+1)
        }
}'  | sort | uniq -c | sort -n | awk '{print $2}')
echo "Successful Login IPs :" 
echo "$Successful_Login_IPs" 
Most_Successful_Login_IP=$(grep "Accepted" "$SCRIPT_DIR/sample_logs/auth.log" |awk '{
    for (i=1; i<=NF; i++)
        if ($i=="from") {
            if ($(i+1)=="invalid")
                print $(i+3)
            else
                print $(i+1)
        }
}'  | sort | uniq -c | sort -n | tail -n 1 | awk '{print $2}')
echo "Most Successful Login IP :"
echo "$Most_Successful_Login_IP"
Most_Successful_Login_Count=$(grep "Accepted" "$SCRIPT_DIR/sample_logs/auth.log" |awk '{
    for (i=1; i<=NF; i++)
        if ($i=="from") {
            if ($(i+1)=="invalid")
                print $(i+3)
            else
                print $(i+1)
        }
}'  | sort | uniq -c | sort -n | tail -n 1 | awk '{print $1}')
echo "Most Successful Login Count :$Most_Successful_Login_Count"
#Failed → Successful login detection
for IP in $Repeated_Failed_login_IPs
do
    echo "$Successful_Login_IPs" | grep -q "^$IP$"
    if [ $? -eq 0 ]
    then
        echo "Failed then Successful login from: $IP"
    fi
done
# Display security summary
echo "--------------------------"
echo "   Security Summary  "
echo "--------------------------"
echo "Suspicious Pattern Detected:$Suspicious_Patterns"
