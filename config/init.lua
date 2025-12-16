--[[
########################################################
  KumoMTA Configuration for zeusbull.com
  Domain: zeusbull.com
  This config policy defines KumoMTA with domain-specific
  configuration for zeusbull.com
  Please read the docs at https://docs.kumomta.com/
  For detailed configuration instructions.
########################################################
]]
--
local kumo = require 'kumo'
--[[ Start of INIT section ]]
--

kumo.on('init', function()
  -- SMTP Listener on port 25
  kumo.start_esmtp_listener {
    listen = '0.0.0.0:25',
    hostname = 'mail.zeusbull.com',
  }

  -- SMTP Submission on port 587 (with STARTTLS)
  kumo.start_esmtp_listener {
    listen = '0.0.0.0:587',
    hostname = 'mail.zeusbull.com',
  }

  -- SMTPS on port 465 (SSL/TLS)
  kumo.start_esmtp_listener {
    listen = '0.0.0.0:465',
    hostname = 'mail.zeusbull.com',
  }

  -- HTTP API Listener
  kumo.start_http_listener {
    listen = '0.0.0.0:8000',
  }

  -- Define data spool
  kumo.define_spool {
    name = 'data',
    path = '/var/spool/kumomta/data',
  }

  -- Define meta spool
  kumo.define_spool {
    name = 'meta',
    path = '/var/spool/kumomta/meta',
  }

  -- Configure logging
  kumo.configure_local_logs {
    log_dir = '/var/log/kumomta',
    -- Flush logs every 10 seconds.
    -- You may wish to set a larger value in your production
    -- configuration; this lower value makes it quicker to see
    -- logs while you are first getting set up.
    max_segment_duration = '10s',
  }
end)
--[[ End of INIT Section ]]

--[[ Start of Non-INIT level config ]]
--

-- Set the default domain for outgoing mail
kumo.on('get_egress_path_config', function(domain, egress_source, site_name)
  return kumo.make_egress_path {
    enable_tls = 'OpportunisticInsecure',
    -- Set HELO/EHLO hostname
    ehlo_domain = 'mail.zeusbull.com',
  }
end)

--[[ End of Non-INIT level config ]]

