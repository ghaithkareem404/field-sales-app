# Field Sales (Cash Van + Pre-Sales) — demo build

Flutter app for field sales reps. This build runs entirely on the phone with sample data; sync is simulated.

## Demo sign-in

No password. Pick one of three sample accounts on the first screen; switch account from the menu on the home screen.

| Account | Role | What it does |
|---|---|---|
| علي حسن · VAN-03 | Cash van rep | Start of day, stock request to the warehouse, load receipt, direct sale from the van, debt collection, returns, end-of-day settlement |
| سارة كريم | Pre-sales rep | Start of day, route visits, pre-orders, debt collection, end of day |
| حيدر جاسم | Warehouse | Prepares van load requests and approved pre-orders, delivers orders, hands collected cash to the cashier |

## Flows

- **Cash van:** start day (count opening van stock) → request stock → warehouse prepares → rep counts and receives → sells from van stock (cash or credit within limits) → collects debts → end of day (cash handover + van stock count).
- **Pre-sales:** start day → visit → pre-order (over the credit limit waits for approval) → warehouse prepares (stock leaves the warehouse) → delivery (cash received, the rest becomes customer debt) → debt collection.

## Build

- Every push to `main` builds a release APK (GitHub Actions) and publishes it under **Releases**. The workflow can also be run manually on any branch.
- The `android/` folder is generated in CI by `flutter create`, so it is not committed.

Run locally: `flutter create --platforms=android .` then `flutter run`.
