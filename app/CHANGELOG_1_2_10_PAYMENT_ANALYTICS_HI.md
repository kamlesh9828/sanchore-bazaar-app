# Sanchore Bazaar 1.2.10+34

- Admin dashboard ke financial totals ab `platform_ledger` ke confirmed `paymentStatus == paid` se validate hote hain.
- Refund-approved/due/paid orders ko platform revenue, customer collections aur commission totals se exclude kiya jata hai.
- Delivered order count operational metric hi rehta hai; unpaid delivered COD orders ko collected revenue nahi maana jata.
- Firebase Emulator/live data par test abhi baki hai.
