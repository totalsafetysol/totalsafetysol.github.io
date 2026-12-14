# Tesla Assistant site

GitHub Pages site for a personal Tesla Fleet API app. It must be served from `https://totalsafetysol.github.io`, because Tesla looks for the key at the root of the domain.

| Path | What it's for |
| --- | --- |
| `.well-known/appspecific/com.tesla.3p.public-key.pem` | Public key Tesla and the car use to check signed commands. Keep it online. |
| `connect/index.html` | Starts Tesla sign-in and sends you to Tesla to approve access. |
| `teslaassistant/index.html` | Redirect URI. Shows the sign-in code Tesla sends back. |
| `.nojekyll` | Makes GitHub Pages publish the `.well-known` folder. |
| `scripts/register-domain.sh` | Registers the domain with Tesla (North America). Run once. |

The private key, client secret and tokens never belong in this repo.
