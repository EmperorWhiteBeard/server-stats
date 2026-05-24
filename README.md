# 🖥 Server Stats

A shell script to analyze basic Linux server performance stats.

## Features
- Total CPU usage
- Memory usage (free vs used with %)
- Disk usage (free vs used with %)
- Top 5 processes by CPU
- Top 5 processes by memory
- OS version, uptime, load average
- Logged-in users
- Failed login attempts

## How to Run

```bash
# Clone the repo
git clone https://github.com/YOUR_USERNAME/server-stats.git
cd server-stats

# Make executable (if needed)
chmod +x server-stats.sh

# Run it
./server-stats.sh

# Run with sudo for failed login stats
sudo ./server-stats.sh
```

## Requirements
- Any Linux distro (Ubuntu, Debian, CentOS, etc.)
- `bc` package (`sudo apt install bc`)

## Project Page
https://roadmap.sh/projects/server-stats
