#!/bin/bash

# This script demonstrates the initial setup of Fail2Ban for SSH security on Rocky Linux 9.
# It covers updating the system, installing Fail2Ban, enabling and starting the service,
# and creating a basic local configuration to override default settings.

# Exit immediately if a command exits with a non-zero status.
set -e

echo "Updating system packages..."
sudo dnf update -y

echo "Installing Fail2Ban..."
sudo dnf install -y fail2ban

echo "Enabling and starting Fail2Ban service..."
sudo systemctl enable fail2ban
sudo systemctl start fail2ban

echo "Creating local Fail2Ban configuration..."
# Copy the default jail.conf to jail.local to make custom changes.
# jail.local will override settings in jail.conf.
sudo cp /etc/fail2ban/jail.conf /etc/fail2ban/jail.local

echo "Configuring SSH jail in jail.local..."
# Basic configuration for SSH protection. Adjust bantime, findtime, and maxretry as needed.
# The 'enabled = true' line is crucial for activating the jail.
# We'll use sed to ensure the SSH section is correctly configured.

# Ensure the [sshd] section is present and enabled
if grep -q "^\[sshd\]" /etc/fail2ban/jail.local;
  then
    # If [sshd] exists, ensure enabled is true
    sudo sed -i "/^\[sshd\]/,/^\[/ s/enabled = .*/enabled = true/"
  else
    # If [sshd] doesn't exist, append it with enabled = true
    echo "
[sshd]" | sudo tee -a /etc/fail2ban/jail.local > /dev/null
    echo "enabled = true" | sudo tee -a /etc/fail2ban/jail.local > /dev/null
fi

# Optionally, set specific parameters like bantime, findtime, maxretry
# Example: Ban for 1 hour (3600 seconds), check every 10 minutes (600 seconds), 5 retries
sudo sed -i "/^\[sshd\]/,/^\[/ s/bantime = .*/bantime = 1h/"
sudo sed -i "/^\[sshd\]/,/^\[/ s/findtime = .*/findtime = 10m/"
sudo sed -i "/^\[sshd\]/,/^\[/ s/maxretry = .*/maxretry = 5/"

echo "Restarting Fail2Ban to apply changes..."
sudo systemctl restart fail2ban

echo "Fail2Ban setup for SSH is complete."
echo "You can check the status with: sudo fail2ban-client status sshd"
