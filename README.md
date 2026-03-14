# Dev Launcher

A PWA that shows your Expo dev servers as tappable cards with live online/offline status. Tap a card to deep link into the Expo dev client. Installable on your home screen.

## Setup

1. Copy the example config and fill in your values:

   ```bash
   cp config.example.json config.json
   ```

2. Edit `config.json` with your servers:

   ```json
   {
     "title": "My App Dev",
     "subtitle": "Tap a server to open in dev client",
     "appScheme": "exp+myapp",
     "servers": [
       {
         "name": "Main",
         "host": "myapp.example.com",
         "port": 8347,
         "key": "main"
       }
     ]
   }
   ```

   - **title** / **subtitle**: shown in the header and PWA name
   - **appScheme**: the Expo dev client URL scheme (e.g. `exp+heated`)
   - **servers[].name**: display name on the card
   - **servers[].host**: the hostname Caddy proxies to Metro
   - **servers[].port**: the local Metro port (used by `gen-info.sh`)
   - **servers[].key**: unique key used for status proxy routes and server info

3. Serve with Caddy (or any static file server):

   ```caddyfile
   devlinks.example.com {
     header Cache-Control "no-store"

     # Proxy status checks to each Metro instance (avoids CORS)
     handle /status/main {
       rewrite * /status
       reverse_proxy localhost:8347
     }

     handle {
       root * /path/to/dev-launcher
       file_server
     }
   }
   ```

   Add a `handle /status/<key>` block for each server in your config.

4. Start the server info poller (shows git branch + directory on each card):

   ```bash
   # Run in a loop (or cron)
   while true; do ./gen-info.sh; sleep 10; done &
   ```

   Requires `jq` and read access to `/proc/<pid>/cwd`.

## Features

- Deep links into Expo dev client on tap
- Auto-polls server status every 10 seconds
- Shows git branch and working directory per server
- Online/offline indicator dot on each card icon
- Installable as PWA (Add to Home Screen on iOS/Android)
- All project-specific config lives in `config.json` (gitignored)
