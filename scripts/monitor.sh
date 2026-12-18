

 #!/bin/bash
# Automated System Monitoring and Log Analyzer
cd "$(dirname "$0")/.." || exit 1
mkdir -p logs reports || exit 1
http_status=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 https://example.com)
ram=$(free -m | awk 'NR==2 {printf "%d", ($3/$2)*100}')
disc=$(df -h / | awk 'NR==2 {print $5}' | tr -d '%')
timestamp=$(date "+%Y-%m-%d %H:%M:%S")
cpu=$(top -b -n2 -d1 | grep "Cpu(s)" | tail -n1 | awk '{printf "%d", 100-$8}')
running=$(uptime -p)
echo "$timestamp" >> logs/memory.log
echo "$timestamp" >> logs/disk.log
echo "$timestamp" >> logs/cpu.log

echo "RAM Usage: $ram%" >> logs/memory.log
echo "disc usage: $disc%" >>logs/disk.log
echo "cpu: $cpu%" >> logs/cpu.log
echo "Faulty feature"
if [ "$ram" -ge 80 ]; then 
echo "warning"
else
echo "usage normal"
fi

check_usage() {
    if [ "$1" -ge "$2" ]; then
        echo "$3 usage high"
    else
        echo "$3 usage normal"
    fi
}

{
    echo "SYSTEM HEALTH REPORT"
    echo "Date: $timestamp"
    echo "Uptime: $running"
    echo "RAM Usage: $ram%"
    echo "Disk Usage: $disc%"
    echo "CPU Usage: $cpu%"

    check_usage "$ram" 80 "RAM"
    check_usage "$disc" 90 "Disk"
    check_usage "$cpu" 80 "CPU"
echo ""
echo "Top 5 CPU-consuming processes:"
ps aux --sort=-%cpu | head -n 6

echo ""
echo "Top 5 RAM-consuming processes:"
ps aux --sort=-%mem | head -n 6

echo ""
echo "NETWORK STATUS"

if ping -c 1 -W 2 8.8.8.8 > /dev/null 2>&1; then
    echo "IP connectivity: OK"
else
    echo "IP connectivity: Failed"
fi

if ping -c 1 -W 2 google.com > /dev/null 2>&1; then
    echo "Domain connectivity: OK"
else
    echo "Domain connectivity: Failed"
fi

echo "HTTP Status: $http_status"

if [ "$http_status" = "200" ]; then
    echo "Web service: Healthy"
else
    echo "Web service: Check failed"
fi
} > reports/health.txt
echo "Testing Git staging"
