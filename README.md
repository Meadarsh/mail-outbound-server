# Mail Outbound Server - KumoMTA Configuration

This repository contains the complete KumoMTA (Kumo Mail Transfer Agent) configuration for the mail outbound server.

## Overview

KumoMTA is a high-performance, open-source mail transfer agent (MTA) designed for sending large volumes of email. This configuration is set up for `zeusbull.com` domain with the mail server hostname `mail.zeusbull.com`.

## Configuration Details

### Domain Configuration
- **Domain**: zeusbull.com
- **Mail Server Hostname**: mail.zeusbull.com
- **Server IP**: 94.250.203.249

### SMTP Listeners
- **Port 25**: Standard SMTP (for receiving mail from other servers)
- **Port 587**: SMTP Submission (with STARTTLS)
- **Port 465**: SMTPS (SSL/TLS encrypted)

### HTTP API
- **Port 8000**: HTTP API listener for KumoMTA management

### TSA (Traffic Shaping API)
- **Port 8008**: TSA HTTP listener (for traffic shaping management)

## File Structure

```
mail-outbound-server/
├── config/
│   ├── init.lua          # Main KumoMTA configuration
│   └── tsa_init.lua      # Traffic Shaping API configuration
├── systemd/
│   └── kumomta.service   # Systemd service file
├── docs/
│   └── DNS_RECORDS.md     # DNS configuration guide
└── README.md             # This file
```

## Installation

### Prerequisites
- KumoMTA installed in `/opt/kumomta`
- Systemd service manager
- Root or sudo access

### Setup Steps

1. **Copy configuration files:**
   ```bash
   # Copy main configuration
   sudo cp config/init.lua /opt/kumomta/etc/policy/init.lua
   
   # Copy TSA configuration (if using TSA)
   sudo cp config/tsa_init.lua /opt/kumomta/etc/policy/tsa_init.lua
   ```

2. **Install systemd service:**
   ```bash
   # Copy service file
   sudo cp systemd/kumomta.service /usr/lib/systemd/system/kumomta.service
   
   # Reload systemd
   sudo systemctl daemon-reload
   
   # Enable and start service
   sudo systemctl enable kumomta
   sudo systemctl start kumomta
   ```

3. **Create required directories:**
   ```bash
   sudo mkdir -p /var/spool/kumomta/{data,meta}
   sudo mkdir -p /var/log/kumomta
   sudo chown -R kumod:kumod /var/spool/kumomta /var/log/kumomta
   ```

4. **Verify installation:**
   ```bash
   sudo systemctl status kumomta
   ```

## DNS Configuration

### Required DNS Records

1. **MX Record:**
   ```
   Type: MX
   Name: @
   Priority: 10
   Value: mail.zeusbull.com
   ```

2. **A Record (Mail Server):**
   ```
   Type: A
   Name: mail
   Value: 94.250.203.249
   ```

3. **SPF Record:**
   ```
   Type: TXT
   Name: @
   Value: v=spf1 mx a ip4:94.250.203.249 ~all
   ```

4. **DMARC Record:**
   ```
   Type: TXT
   Name: _dmarc
   Value: v=DMARC1; p=none; rua=mailto:postmaster@zeusbull.com
   ```

5. **PTR Record (Reverse DNS):**
   ```
   IP: 94.250.203.249 → mail.zeusbull.com
   ```
   **Note:** PTR records must be set by your hosting provider (Contabo in this case).

## Service Management

### Start/Stop/Restart Service
```bash
sudo systemctl start kumomta
sudo systemctl stop kumomta
sudo systemctl restart kumomta
```

### View Logs
```bash
# System logs
sudo journalctl -u kumomta -f

# KumoMTA logs
tail -f /var/log/kumomta/*.log
```

### Check Queue Status
```bash
/opt/kumomta/sbin/kcli queue-summary
```

## Testing

### Send Test Email
```python
import smtplib
from email.mime.text import MIMEText

msg = MIMEText('Test email from KumoMTA')
msg['From'] = 'test@zeusbull.com'
msg['To'] = 'recipient@example.com'
msg['Subject'] = 'Test Email'

server = smtplib.SMTP('localhost', 25)
server.sendmail('test@zeusbull.com', ['recipient@example.com'], msg.as_string())
server.quit()
```

## Configuration Customization

### Changing Domain/Hostname
Edit `config/init.lua` and replace:
- `mail.zeusbull.com` with your mail server hostname
- Update the `ehlo_domain` in `get_egress_path_config`

### Changing Ports
Modify the `listen` parameter in the respective listener configurations in `config/init.lua`.

### Logging Configuration
Adjust `max_segment_duration` in the `configure_local_logs` section to change log flush frequency.

## Troubleshooting

### Service Won't Start
1. Check logs: `sudo journalctl -u kumomta -n 50`
2. Verify configuration syntax: `/opt/kumomta/sbin/kumod --policy /opt/kumomta/etc/policy/init.lua --check`
3. Check file permissions and ownership

### Emails Not Delivering
1. Verify DNS records (SPF, MX, A, PTR)
2. Check queue status: `/opt/kumomta/sbin/kcli queue-summary`
3. Review logs: `tail -f /var/log/kumomta/*.log`
4. Test SMTP connectivity: `telnet gmail-smtp-in.l.google.com 25`

### Port Conflicts
If ports 25, 587, 465, or 8000 are already in use:
```bash
sudo netstat -tlnp | grep -E ":25|:587|:465|:8000"
```

## Security Notes

- Ensure firewall rules allow necessary ports
- Keep KumoMTA updated to the latest version
- Regularly review and update DNS records
- Monitor logs for suspicious activity
- Use TLS/SSL for email submission (ports 587, 465)

## Resources

- [KumoMTA Documentation](https://docs.kumomta.com/)
- [KumoMTA GitHub](https://github.com/KumoCorp/kumomta)
- [SPF Record Syntax](https://www.openspf.org/SPF_Record_Syntax)
- [DMARC Guide](https://dmarc.org/wiki/FAQ)

## License

This configuration is provided as-is for use with KumoMTA.

## Support

For issues related to:
- **KumoMTA**: Check [KumoMTA Documentation](https://docs.kumomta.com/)
- **DNS Configuration**: Contact your DNS provider
- **PTR Records**: Contact your hosting provider (Contabo)

---

**Last Updated**: December 2025
**KumoMTA Version**: 2025.12.02

