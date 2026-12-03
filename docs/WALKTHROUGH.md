# Walkthrough recording script

**Target length 4 minutes 15 seconds**

Use a fresh emulator or test installation so the starting wallet and empty views are predictable. Open the app before recording and leave the rate at Normal. Keep the device screen and any narration legible.

| Time | Show on screen | Suggested narration |
| --- | --- | --- |
| 0:00–0:25 | Open Watchlists, Market, Trade and Holdings briefly. Show the empty Favorites list and the empty portfolio. | “021 Trading App is a local trading simulation. It follows ten stocks and starts with a ₹5,00,000.00 simulated wallet.” |
| 0:25–1:10 | Add RELIANCE, TCS and INFY to Favorites. Drag TCS above RELIANCE and remove INFY. Create a second list, rename it Research and add RELIANCE there too. Show its live quote in both lists. Create and delete a temporary list to demonstrate confirmation. | “Each list saves its own stock order. Both lists subscribe to the same current quote for RELIANCE.” |
| 1:10–1:40 | Scroll Market. Open the rate menu and choose Stress. Point out the brief up and down highlights at the last price and the separate Day change figures. Return to Favorites and back to Market. | “The simulated market continues across tabs. Stress runs at about six updates per stock per second. The highlight tracks the last move, and Day change compares with the previous close.” |
| 1:40–2:30 | Tap RELIANCE from Favorites. Enter `1.5` and submit to show invalid quantity. Enter `1000000` for insufficient funds. Change to `2`, show the live estimate, place the buy, and point out the exact executed price and cash after fill. Buy a small ITC position so the portfolio will still contain a holding after the RELIANCE exit. | “The estimate follows the live price. The transaction validates the amount and captures the fill price when I submit.” |
| 2:30–3:20 | Open Holdings. Show total invested, current value and live P&L. Show the Gainers and Losers filters, return to All, then switch among P&L, Symbol and Current value. Tap RELIANCE, try selling `3` while holding `2`, then sell one share. Show the residual holding and sell the final share. | “Holdings opens the same ticket on Sell. A partial sale keeps the remaining cost basis, and a full exit removes the position.” |
| 3:20–3:55 | Show the order history, force-stop the app and relaunch it from the launcher. Reopen both lists and show the reordered Favorites. Check cash on the ticket, the retained ITC position and the order history. | “The SQLite file retains the lists, positions, wallet and fills across a process restart. The simulation starts a fresh price sequence.” |
| 3:55–4:15 | Show the README and test documentation briefly. | “Riverpod shares one market feed. SQLite commits cash, holdings and order history together. Amounts use integer paise. The README links the device tests and measured stress results.” |

Record the actual fill values shown during the demo. Use the final public GitHub URL and the recorded video or its accessible link in the assignment submission.
