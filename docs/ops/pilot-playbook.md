# OpenWok Pilot Playbook

This playbook documents the manual operational procedures for the OpenWok pilot.

## Order Monitoring
1. Monitor the Operator Console. 
2. Any order in `Created` or `Confirmed` without an assigned courier needs attention.

## Courier Assignment
- The system automatically selects a courier if available.
- If reassignment is needed or dispatch fails, click **Assign Courier** on the Operator Console.

## Restaurant Unavailable
- If a restaurant cannot accept orders, the Operator must inform them and set the order to `Cancelled` with a note.
- Toggle the restaurant status in their profile to `Inactive` if they are closing early.

## Manual Refunds
1. Create a `Dispute` record via the operator tools for the order.
2. Log into the Stripe Dashboard to issue the refund.
3. Resolve the Dispute in the Operator Console with a resolution note "Refunded via Stripe".

## Payouts
- Payouts to restaurants are calculated from the Admin Metrics dashboard.
- For the first 3-5 restaurants, perform payouts weekly via manual bank transfer or Stripe manual payouts.
