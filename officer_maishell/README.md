# Maishell — Officer App (Barick Staff Application)

## Setup: Clone admin app, strip admin features, run this Maishell.

## Features (12)
| Seq | Feature | Level | JSON |
|-----|---------|-------|------|
| 1 | Shell + Auth | — | Copied from admin |
| 2 | customer | L1 | level_1/customer.json |
| 3 | product_catalog | L1 | level_1/product_catalog.json |
| 4 | promotion_feed | L1 | level_1/promotion_feed.json |
| 5 | visit | L2 | level_2/visit.json |
| 6 | weekly_plan | L2 | level_2/weekly_plan.json |
| 7 | daily_report | L3 | level_3/daily_report.json |
| 8 | conversation | L1 | level_1/conversation.json |
| 9 | notification_inbox | L1 | level_1/notification_inbox.json |
| 10 | officer_dashboard | L4 | level_4/officer_dashboard.json |
| 11 | push_notification | L5 | level_5/push_notification.json |
| 12 | location_service | L5 | level_5/location_service.json |

## Commands
```powershell
.\Generate-All.ps1              # Generate all
.\Generate-All.ps1 -DryRun      # Preview
.\Generate-All.ps1 -Force       # Overwrite
```
