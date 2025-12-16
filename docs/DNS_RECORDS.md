# DNS Records Configuration Guide

This document outlines the required DNS records for proper email delivery with KumoMTA.

## Server Information

- **Domain**: zeusbull.com
- **Mail Server Hostname**: mail.zeusbull.com
- **Server IP**: 94.250.203.249
- **Hosting Provider**: Contabo

## Required DNS Records

### 1. MX Record (Mail Exchange)

**Purpose**: Tells other mail servers where to send email for your domain.

```
Type: MX
Name: @ (or zeusbull.com)
Priority: 10
Value: mail.zeusbull.com
TTL: 3600
```

### 2. A Record (Mail Server)

**Purpose**: Resolves the mail server hostname to an IP address.

```
Type: A
Name: mail
Value: 94.250.203.249
TTL: 3600
```

### 3. SPF Record (Sender Policy Framework)

**Purpose**: Authorizes which servers can send email on behalf of your domain.

```
Type: TXT
Name: @ (or zeusbull.com)
Value: v=spf1 mx a ip4:94.250.203.249 ~all
TTL: 3600
```

**Explanation**:
- `v=spf1`: SPF version 1
- `mx`: Allow the MX record hostname
- `a`: Allow the A record for the domain
- `ip4:94.250.203.249`: Explicitly allow this IP address
- `~all`: Soft fail for all other sources (use `-all` for hard fail in production)

### 4. DMARC Record (Domain-based Message Authentication)

**Purpose**: Provides email authentication and reporting.

```
Type: TXT
Name: _dmarc
Value: v=DMARC1; p=none; rua=mailto:postmaster@zeusbull.com
TTL: 3600
```

**Explanation**:
- `v=DMARC1`: DMARC version 1
- `p=none`: Policy is none (monitoring mode)
- `rua=mailto:postmaster@zeusbull.com`: Aggregate reports email address

**Note**: Change `p=none` to `p=quarantine` or `p=reject` after testing.

### 5. PTR Record (Reverse DNS)

**Purpose**: Reverse DNS lookup - critical for email deliverability, especially with Gmail.

```
IP Address: 94.250.203.249
Hostname: mail.zeusbull.com
```

**Important**: 
- PTR records must be set by your hosting provider (Contabo)
- Contact Contabo support to request this change
- This is often the cause of emails being rejected by Gmail

## Verification Commands

### Check MX Record
```bash
dig MX zeusbull.com +short
```

### Check A Record
```bash
dig A mail.zeusbull.com +short
```

### Check SPF Record
```bash
dig TXT zeusbull.com +short | grep spf
```

### Check DMARC Record
```bash
dig TXT _dmarc.zeusbull.com +short
```

### Check PTR Record
```bash
dig -x 94.250.203.249 +short
```

## DNS Propagation

After updating DNS records:
- **TTL-based**: Changes typically propagate within the TTL duration (usually 3600 seconds = 1 hour)
- **Full propagation**: Can take up to 24-48 hours globally
- **Testing**: Use `dig` or online DNS checkers to verify propagation

## Common Issues

### Emails Not Delivering to Gmail

**Symptoms**: Emails accepted by KumoMTA but not received in Gmail inbox.

**Common Causes**:
1. **Missing PTR Record**: Most common issue
   - Solution: Contact hosting provider to set PTR record
2. **Incorrect SPF Record**: IP not included in SPF
   - Solution: Update SPF to include `ip4:94.250.203.249`
3. **Low Sender Reputation**: New IP address
   - Solution: Start with small volumes, build reputation over time
4. **DMARC Policy Too Strict**: If set to `p=reject` without proper setup
   - Solution: Start with `p=none` for monitoring

### SPF Record Too Long

If you have multiple IPs, ensure the SPF record doesn't exceed 255 characters. Use multiple TXT records if needed (though not all providers support this).

### PTR Record Mismatch

The PTR record must match the hostname used in EHLO/HELO commands. In this configuration, it's set to `mail.zeusbull.com`.

## Testing Email Deliverability

### Online Tools
- [MXToolbox](https://mxtoolbox.com/)
- [Mail-Tester](https://www.mail-tester.com/)
- [Google Postmaster Tools](https://postmaster.google.com/)

### Command Line Testing
```bash
# Test SMTP connectivity
telnet gmail-smtp-in.l.google.com 25

# Check DNS records
dig MX zeusbull.com +short
dig A mail.zeusbull.com +short
dig TXT zeusbull.com +short
dig -x 94.250.203.249 +short
```

## Best Practices

1. **Start with Monitoring**: Use `p=none` in DMARC initially
2. **Gradually Tighten**: Move to `p=quarantine` then `p=reject`
3. **Monitor Reports**: Check DMARC reports regularly
4. **Keep Records Updated**: Update SPF when adding new sending IPs
5. **PTR is Critical**: Always ensure PTR record matches your mail server hostname
6. **Regular Audits**: Periodically verify all DNS records are correct

## Contact Information

For DNS-related issues:
- **DNS Provider**: Your domain registrar or DNS hosting provider
- **PTR Records**: Contact Contabo support (hosting provider)
- **Domain Registrar**: Where you purchased zeusbull.com

---

**Last Updated**: December 2025

