

# 🔫 Kill Logs — Discord Kill Logger for FiveM



\*\*Kill Logs\*\* is a lightweight FiveM resource that logs player kills directly to a \*\*Discord webhook\*\*, including:

\- Killer and victim \*\*names\*\*

\- \*\*Discord mentions\*\* (if they have a linked Discord ID)

\- \*\*Weapon used\*\*

\- Server IDs for both players  



Perfect for staff moderation, RP evidence, and server statistics.



---



\## ⚙️ Features



✅ Logs all player kills to Discord  

✅ Mentions killer and victim using their Discord IDs (`<@discordid>`)  

✅ Includes weapon hash used in the kill  

✅ Easy configuration via `config.lua`  

✅ Works with the default `baseevents` resource (adaptable to others like ESX/ox\_core)  

✅ Clean, color-coded Discord embeds  



---



\## 📦 Installation



1\. \*\*Download or copy\*\* this resource into your server’s `resources` folder:

&nbsp;  ```

&nbsp;  resources/killlogs/

&nbsp;  ├── fxmanifest.lua

&nbsp;  ├── config.lua

&nbsp;  └── server.lua

&nbsp;  ```



2\. \*\*Edit\*\* the `config.lua` file and paste your Discord webhook URL:

&nbsp;  ```lua

&nbsp;  KILLLOGS = {

&nbsp;    webhook = "https://discord.com/api/webhooks/XXXXX/YYYYY", -- Replace this

&nbsp;    username = "KillLogs",

&nbsp;    avatar\_url = "",

&nbsp;    mentionVictim = true,

&nbsp;    mentionKiller = true,

&nbsp;  }

&nbsp;  ```



3\. \*\*Add this line\*\* to your `server.cfg`:

&nbsp;  ```cfg

&nbsp;  ensure killlogs

&nbsp;  ```



4\. \*\*Restart your server\*\* or type `/restart killlogs` in the console.



---



\## 🧠 How It Works



\- The script listens for the event:  

&nbsp; ```lua

&nbsp; baseevents:onPlayerKilled

&nbsp; ```

&nbsp; which provides information about the killer and the victim.



\- When triggered, the script:

&nbsp; - Extracts both players’ Discord IDs (if available)

&nbsp; - Formats a Discord embed with player info

&nbsp; - Sends it to your configured webhook



\*\*Example Discord Message:\*\*

```

Player Kill

Killer: @JohnDoe (Server ID: 3)

Victim: @JaneDoe (Server ID: 7)

Weapon: WEAPON\_ASSAULTRIFLE

```



---



\## 🔧 Adapting to Other Frameworks



If your server uses \*\*ESX\*\*, \*\*ox\_core\*\*, or a custom death handler:



1\. Find the server event your framework emits on death (e.g. `esx:onPlayerDeath`, `playerDied`, etc.)

2\. Replace this line in `server.lua`:

&nbsp;  ```lua

&nbsp;  AddEventHandler('baseevents:onPlayerKilled', function(killerServerId, weaponHash)

&nbsp;  ```

&nbsp;  with your event name and arguments.



---



\## ⚠️ Notes \& Tips



\- For Discord mentions to work, players \*\*must have linked their Discord account\*\* to FiveM.

\- If your server is high-traffic, Discord may \*\*rate-limit\*\* webhook requests.  

&nbsp; You can add message batching or a cooldown if needed.

\- Don’t share your webhook URL publicly — anyone with it can post messages.



---



\## 🧾 License



MIT License — free to modify, distribute, or use on public/private servers.  

Credit appreciated but not required ❤️



