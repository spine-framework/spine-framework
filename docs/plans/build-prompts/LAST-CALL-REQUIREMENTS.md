---
title: "Build prompt — Last Call (reference corpus)"
status: active
kind: plan
class: point-in-time
describes:
  npm_version: "0.10.5"
  commit: "1699cfe9"
provenance:
  - { kind: doc, ref: "Provenance corpus for LAST-CALL-BUILD — owner-authored product requirements received 2026-12-03", label: observed }
---

# Build Prompt: Last Call

## 1. What We Are Building

Last Call is a mobile-first application that enables businesses to monetize available capacity that would otherwise go unsold.

An empty restaurant table, an unbooked massage appointment, an available hotel room or an empty seat on a fishing charter represents revenue that may be permanently lost.

Last Call enables businesses to publish last-minute offers and makes those offers discoverable by nearby customers.

**The business has something available. The customer wants it. Last Call connects them.**

We are not building a reservation management system, a payment platform, a marketing platform or a comprehensive business management application.

We are solving one problem: helping businesses monetize expiring capacity.

## 2. Product and Business Objectives

- An offerer can create, publish and share an offer in 30 seconds or less.
- A returning customer can claim an offer in as few as one or two clicks.
- Customers discover geographically relevant opportunities.
- Businesses generate revenue they would otherwise lose.
- Normal application usage introduces new customers and businesses to Last Call.
- Businesses pay an inexpensive monthly subscription.
- Customers participate for free.
- Operating costs remain extremely low.

The aspirational commercial objective is to reach $1 million in ARR within 90 days of launch without an existing customer list or paid advertising.

This requires an exceptionally low-friction experience, organic distribution and a compelling economic reason for businesses to subscribe.

**Sophisticated simplicity must guide every product decision.**

## 3. Who Uses Last Call?

### Offerers

Any business with time-sensitive, unsold capacity.

Examples include:

- Restaurants with available tables.
- Wineries with available tasting reservations.
- Hair salons with cancelled appointments.
- Massage therapists with available appointments.
- Hotels with vacant rooms.
- Golf courses with available tee times.
- Fishing charters with empty seats.
- Tour operators with available reservations.
- Fitness instructors with available class spaces.
- Entertainment venues with unsold seats.
- Service providers with unexpected openings.

Last Call must not be designed exclusively around any particular industry.

### Customers

Anyone interested in discovering and claiming last-minute opportunities near their current location or other locations of interest.

Customers should not need to subscribe or pay Last Call to participate.

An individual can be both an offerer and a customer without maintaining separate identities.

### System Administrators

The individuals responsible for operating Last Call, managing subscriptions, addressing abuse, resolving accountability disputes and monitoring product performance.

## 4. Offerer Experience

### Initial Setup

The offerer configures:

- Business name.
- Business description (optional).
- Business logo or photo (optional).
- Business website (optional).
- Contact information.
- Business location or locations.
- Accepted payment methods.
- Default customer instructions (optional).
- Subscription.

Information configured during setup should be reused automatically when creating offers.

Do not repeatedly ask for information already known.

### Creating an Offer

The primary action in the offerer UI is **Create Offer**.

An offer consists of:

| Field | Requirement |
|---|---|
| Title | Required |
| Description | Optional |
| Photo | Optional |
| Regular price | Optional |
| Last Call price | Required |
| Unit being offered | Required |
| Quantity available | Required |
| Available date and time | Required |
| Claim deadline | Required; sensible default |
| Location | Defaults to primary business location |
| Special instructions | Optional |

The unit being offered must be flexible enough to accommodate tables, seats, appointments, rooms, tickets and other forms of capacity.

The price applies to the defined unit. For example, a restaurant must be able to offer a table for two at a total price or individual seats at a per-person price.

Provide sensible defaults wherever possible.

The offerer selects **Publish & Share**.

The offer is immediately:

- Published to the offerer's public storefront.
- Available through its unique public URL.
- Discoverable by geographically relevant customers.
- Eligible for relevant customer notifications.
- Available to share through supported device sharing capabilities.

### Example Offer

**Sunset Wine Tasting**

- Regular price: $65/person.
- Last Call price: $25/person.
- Available: Four seats.
- When: Today at 5 PM.
- Claim before: Today at 4:30 PM.
- Location: Business's configured location.
- Payment: Directly to the business.

### Managing Offers

Offerers can:

- Create offers.
- Edit offers.
- Duplicate previous offers.
- Share offers.
- Adjust remaining availability.
- View confirmed claims.
- Cancel offers.
- View upcoming commitments.
- Mark commitments fulfilled.
- Report no-shows.
- View historical offers.

Duplicating an offer should reuse its previous information while requiring the offerer to confirm the new availability and expiration.

Do not allow changes to silently invalidate confirmed commitments.

### Managing Claims

The offerer can see:

- Customer name.
- Verified contact information necessary for fulfillment.
- Quantity claimed.
- Scheduled date and time.
- Relevant instructions.
- Commitment status.

The offerer should be able to mark each commitment as fulfilled or no-show in one interaction.

Do not require the offerer to record payment information.

### Public Business Storefront

Every business receives a permanent public storefront containing:

- Business name.
- Business description and branding.
- Business location information.
- Active Last Call offers.
- Accepted payment methods.
- Website or contact information, where configured.
- Ability to follow the business.
- Ability to share the storefront.

Each storefront has a permanent URL and QR code.

A restaurant should be able to place a QR code on its door or counter inviting customers to follow its Last Call offers.

The QR code and storefront URL remain unchanged as individual offers come and go.

## 5. Customer Experience

### Public Browsing

Anyone can:

- Discover available offers.
- Search by location.
- View individual offers.
- View business storefronts.
- Share offers and storefronts.

Registration and application installation must not be required for browsing or sharing.

### Discovering Offers

The primary customer experience is discovering relevant, nearby opportunities.

Each offer should clearly communicate:

- What is being offered.
- Business name.
- Offer price.
- Original price and savings, when provided.
- Available quantity.
- Available date and time.
- Distance from the customer's selected location.
- Time remaining to claim.
- Photo, when available.

Customers can search by keyword, filter by basic categories and sort by proximity, newest or expiring soon.

Expired and sold-out offers should not clutter discovery results.

### Viewing an Offer

The offer detail page displays:

- Complete offer information.
- Business information.
- Location.
- Available quantity.
- Price and applicable unit.
- Claim deadline.
- Cancellation conditions.
- Accepted payment methods.
- Special instructions.
- Claim action.
- Share action.
- Follow business action.

The customer should immediately understand what they are claiming, what it costs, when they must arrive and how they are expected to pay.

### Claiming an Offer

A returning authenticated customer should be able to:

1. Select the quantity desired.
2. Claim the offer.

The claim is automatically confirmed when sufficient availability exists and the customer is eligible to participate.

No manual business approval is required.

The customer receives confirmation containing:

- Business name.
- Offer details.
- Confirmed quantity.
- Total expected price.
- Date and time.
- Business address.
- Directions link.
- Accepted payment methods.
- Special instructions.
- Cancellation conditions.

The customer can cancel the commitment from the confirmation or their upcoming commitments.

A confirmed claim is a commitment to participate. It is not confirmation of payment.

### Customer Commitments

Customers can view:

- Upcoming commitments.
- Fulfilled commitments.
- Cancelled commitments.
- Reported no-shows.

Upcoming commitments should provide immediate access to directions, offer details and cancellation.

### Following Businesses

Customers can follow businesses they are interested in.

Following a business allows customers to:

- Quickly access its storefront.
- Discover its active offers.
- Receive new-offer notifications according to their preferences.

Following should not introduce social networking functionality.

## 6. Location and Proximity

Proximity is fundamental to Last Call.

Customers should not receive irrelevant offers simply because those offers exist.

### Current Location

Customers can use their current device location, with permission, to discover nearby offers.

The discovery experience should update when the customer selects a different location or refreshes their current location.

Location permission must not be mandatory.

### Saved Locations

Customers can configure multiple named locations.

Examples:

- Home.
- Work.
- Favorite destinations.
- Places they frequently visit.
- Upcoming travel destinations.

Each saved location has:

- Name.
- Geographic location.
- Independent search radius.
- Enabled or disabled notification status.

Customers can also search around an arbitrary location without permanently saving it.

### Proximity Controls

Customers must be able to change their selected location and search radius directly from discovery.

A proposed initial default radius is five miles.

Provide simple radius options such as:

- 1 mile.
- 2 miles.
- 5 miles.
- 10 miles.
- 25 miles.
- 50 miles.

Show the distance to each offer.

Do not require customers to navigate into settings simply to change where they are searching.

### Business Locations

Businesses can configure one or multiple locations.

The primary business location is automatically selected when creating an offer.

Businesses with multiple locations select the location applicable to the offer.

### Notification Proximity

Saved locations and their associated radii determine eligibility for location-based new-offer notifications.

Customers can independently enable or disable notifications for each location.

Do not continuously track customer movements.

Use current device location for discovery while the application is being used. Use saved locations for ongoing notification targeting.

## 7. Availability and Commitment Management

Last Call must reliably manage the capacity published through the application.

When an offer is claimed:

- Reduce remaining availability.
- Confirm the commitment.
- Notify the customer.
- Notify the offerer.

Prevent simultaneous claims from exceeding available capacity.

When all available capacity is claimed:

- Stop accepting new claims.
- Mark the offer sold out.
- Remove it from active discovery.

When a customer cancels:

- Notify the offerer.
- Restore availability if the offer remains valid and the capacity can still be resold.
- Make the offer discoverable again if appropriate.

When the claim deadline passes:

- Stop accepting new claims.
- Expire the offer.
- Remove it from active discovery.
- Preserve existing confirmed commitments.

When a business cancels an offer:

- Notify all affected customers.
- Prevent further claims.
- Record the cancellation.
- Apply applicable accountability rules.

Historical offer URLs should remain accessible with a clear expired, cancelled or sold-out status and a link to the business's currently available offers.

Last Call manages only the capacity explicitly published to Last Call. It does not manage the business's overall capacity or reservations.

The business remains responsible for keeping its published availability accurate.

## 8. Payments Between Businesses and Customers

Last Call does not process customer payments.

The business configures its accepted payment methods once.

Examples include:

- Cash.
- Credit/debit card.
- Venmo.
- PayPal.
- Zelle.
- Cash App.
- Apple Pay.
- Google Pay.
- Check.
- Other.

These payment methods automatically appear on the business's storefront and offers.

The customer pays the business directly.

Last Call does not:

- Collect customer payments.
- Collect deposits.
- Transfer money.
- Verify payments.
- Calculate customer transaction taxes.
- Issue customer transaction refunds.
- Charge transaction commissions.
- Manage escrow.
- Manage merchant payouts.
- Resolve financial disputes between customers and businesses.

The business is responsible for payment collection, applicable taxes, refunds, fulfillment and transaction disputes.

A commitment marked fulfilled does not mean payment has been verified.

**The only money Last Call collects is its own subscription revenue.**

## 9. Subscription Management

The proposed initial business model is:

| | Customer | Offerer |
|---|---|---|
| Monthly subscription | Free | $9.99 |
| Browse offers | Yes | Yes |
| Claim offers | Yes | Yes |
| Publish offers | No | Unlimited |
| Public business storefront | No | Yes |
| Transaction commission | None | None |

Use Stripe for subscription management.

Offerers can:

- Subscribe.
- View subscription status.
- Update their payment method.
- View billing history.
- Cancel their subscription.

Automatically handle subscription lifecycle events, including successful payments, failed payments, cancellations and expired subscriptions.

Enforce subscription entitlements.

An expired subscription prevents the publication of new offers and the acceptance of new commitments against existing offers.

An expired subscription must not prevent the business from managing, cancelling or fulfilling existing commitments.

Subscription pricing must be configurable without requiring application development.

Do not introduce complicated subscription tiers, usage-based billing or transaction fees.

## 10. Identity and Authentication

Provide a low-friction authentication experience.

Users must be able to browse and share without authentication.

Authentication is required to:

- Publish offers.
- Claim offers.
- Follow businesses.
- Save locations and preferences.
- Manage commitments.

Use passwordless authentication with verified contact information.

Maintain persistent authenticated sessions.

A returning customer should not need to repeatedly enter their name or contact information when claiming offers.

Collect only the personal information necessary to facilitate participation, communication and accountability.

Provide account deletion and appropriate personal information management.

## 11. Push Notifications

Notifications are fundamental to Last Call because the value of an offer expires rapidly.

A customer discovering an offer tomorrow that was available yesterday receives no value.

### Customer Notifications

- Relevant nearby offer published.
- New offer from a followed business.
- Claim confirmed.
- Offer modified.
- Offer cancelled.
- Upcoming commitment reminder.
- Infraction reported.
- Strike issued or withdrawn.
- Penalty Box entered or exited.

### Offerer Notifications

- New claim.
- Customer cancellation.
- Offer sold out.
- Offer expired.
- Upcoming commitment.
- Infraction reported.
- Accountability-related events.
- Subscription-related events.

### Notification Preferences

Customers can configure:

- Saved locations eligible for notifications.
- Proximity radius for each location.
- Categories of interest.
- Notifications from followed businesses.
- Immediate notifications or daily digest.
- Quiet hours.
- Promotional notification preferences.

Do not send duplicate notifications when an offer matches multiple locations or preferences.

Do not send stale notifications for expired or unavailable offers.

Notifications must deep-link directly to the relevant offer, commitment or action.

Support push notifications on compatible devices.

Use email as a fallback for essential confirmations, cancellations, commitment reminders and accountability-related communications.

Do not require customers to enable push notifications to participate.

The objective is timely, relevant notifications rather than notification volume.

## 12. Accountability — The Penalty Box

Last Call depends on participants honoring their commitments.

A customer claiming a restaurant table and failing to show up may cause the business to permanently lose an opportunity to sell that table.

A business failing to honor a confirmed offer wastes the customer's time.

Accountability must work in both directions.

### Qualifying Infractions

- Customer fails to attend a confirmed commitment.
- Customer cancels after the applicable cancellation deadline.
- Business fails to honor a confirmed commitment.
- Business cancels without sufficient notice.

A customer or business cancelling within the allowed cancellation window does not receive a strike.

Cancellation conditions must be communicated before a commitment is confirmed.

### Reporting an Infraction

After the scheduled commitment time, the business can mark a commitment as:

- Fulfilled.
- No-show.

Customers can report businesses that fail to honor confirmed commitments.

Keep reporting extremely simple.

An unmarked commitment must not automatically generate an infraction.

Prevent duplicate infractions arising from the same incident.

Notify the affected party when an infraction is reported.

Provide an opportunity to dispute an incorrect report.

Disputed infractions require an appropriate resolution process before they result in or extend a suspension.

### Three-Strike Policy

Proposed initial policy:

| Event | Consequence |
|---|---|
| First active strike | Warning |
| Second active strike | Final warning |
| Third active strike | Seven-day Penalty Box |
| Second Penalty Box occurrence | 30-day suspension |
| Third Penalty Box occurrence | 90-day suspension |
| Continued abuse | Administrative review |

Individual strikes expire after 90 days.

Strikes that triggered a completed penalty must not immediately trigger another penalty upon reinstatement.

Thresholds, strike expiration periods, cancellation rules and penalty durations must be configurable.

### Penalty Box Restrictions

A restricted customer cannot make new claims.

A restricted offerer cannot publish new offers or receive new commitments.

Restricted users retain access to:

- Public browsing.
- Sharing public offers.
- Existing commitments.
- Cancellation.
- Fulfillment.
- Their account.
- Infraction disputes.

Automatically restore participation privileges when the applicable penalty expires.

### Accountability UI

Users can privately view:

- Active strikes.
- Reasons for strikes.
- Strike expiration dates.
- Current restrictions.
- Remaining time in the Penalty Box.

The reporting party or an administrator can withdraw an incorrect infraction.

Do not introduce public ratings, reviews, reputation scores or public shaming.

The purpose of the Penalty Box is to encourage reliable participation and protect the value Last Call provides.

## 13. Organic Growth

Last Call must generate its own distribution opportunities through normal usage.

Sharing is core product functionality, not an optional marketing feature.

### Sharing Offers

Every offer has:

- Unique public URL.
- Native device sharing where supported.
- Copy link.
- QR code.
- Attractive social media link preview.

Anyone can share an offer without registering or installing the application.

### Sharing Businesses

Every business has:

- Permanent storefront URL.
- Permanent storefront QR code.
- Native sharing.
- Copy link.
- Follow action.

Businesses should be able to distribute their storefront through:

- Existing websites.
- Social media.
- Email.
- Text messages.
- Physical signage.
- Table cards.
- Printed materials.
- Existing customer communications.

### Visitor Conversion

Public offer and storefront pages include a clear but unobtrusive invitation to become an offerer.

Example:

**Have availability that would otherwise go unsold? Create your own Last Call.**

Appropriate public pages should be discoverable by search engines.

Do not make expired offers appear available to search engines or visitors.

### Cold-Start Requirement

Last Call must provide value to the very first paying business.

A business must be able to publish an offer and share it with its own audience even if no other businesses or customers are using Last Call.

The application becomes more valuable as local participation increases.

Do not make the initial value proposition dependent on marketplace adoption.

## 14. Mobile-First User Experience

The primary usage scenario is someone pulling out their phone to create or claim an offer.

Support:

- Responsive mobile, tablet and desktop experiences.
- Camera access.
- Photo library access.
- Image optimization.
- Native device sharing.
- Device location with permission.
- Push notifications on supported devices.
- Home-screen installation where supported.
- Persistent authenticated sessions.
- Appropriate fallbacks when device capabilities are unavailable.

A Progressive Web App is the intended initial experience unless there is a compelling reason to propose an alternative.

Installation must not be mandatory.

Provide appropriate guidance for enabling push notifications where installation or additional permissions are required.

Prioritize performance, accessibility, minimal data usage and minimal interaction.

### Proposed Primary Navigation

Keep the primary navigation extremely limited.

- **Discover:** Find nearby offers.
- **Following:** View followed businesses.
- **Create:** Publish an offer.
- **Commitments:** Manage upcoming and historical commitments.
- **Profile:** Manage account, business, subscription, locations and preferences.

This is a proposed interaction model rather than a prescribed implementation.

The primary navigation and offerer management experience should remain intuitive without requiring user training.

## 15. System Administration

Provide the minimum functionality necessary to operate Last Call responsibly.

Administrators can:

- View and manage users.
- View and manage businesses.
- View subscription status.
- View offers.
- Review reported listings.
- Remove prohibited listings.
- Suspend and reinstate users.
- Review reported infractions.
- Resolve disputes.
- Withdraw incorrect strikes.
- Configure accountability policies.
- Configure subscription pricing.
- Configure offer categories and prohibited listing categories.
- Monitor application health.
- View operational and commercial metrics.

Users must be able to report inappropriate offers or behavior and block unwanted interactions.

Prevent businesses from publishing fraudulent, misleading, unlawful or otherwise prohibited offers.

Do not expose unnecessary personal information.

Do not build a comprehensive back-office, customer support or business management platform.

## 16. Business Intelligence

We need sufficient information to determine whether Last Call delivers value, whether businesses are willing to pay and whether the application can grow organically.

These metrics are primarily for internal use.

### Commercial Metrics

- Paying subscribers.
- Monthly recurring revenue.
- Annual recurring revenue.
- Subscription conversion.
- Subscription churn.
- Application operating costs.
- Gross margin.

### Acquisition and Growth

- Unique visitors.
- Registered customers.
- Registered businesses.
- Acquisition source where identifiable.
- Visitor-to-registration conversion.
- Customer-to-offerer conversion.
- Sharing actions.
- Visitors attributable to shared offers.
- Businesses acquired through shared offers.
- Geographic concentration of customers and businesses.

### Activation and Engagement

- Time from registration to first published offer.
- Time required to publish an offer.
- Time from publication to first claim.
- Time required to claim an offer.
- Active businesses.
- Active customers.
- Offers published.
- Offers claimed.
- Repeat offerer usage.
- Repeat customer usage.
- Followed businesses.
- Notification engagement.

### Offer Performance

- Capacity published.
- Capacity claimed.
- Capacity fulfilled.
- Capacity expired without being claimed.
- Claim rate.
- Fulfillment rate.
- Cancellation rate.
- No-show rate.
- Claimed offer value.
- Fulfilled offer value.

Last Call does not process customer transactions. Do not represent claimed or fulfilled offer values as verified revenue.

### Accountability

- Reported infractions.
- Confirmed strikes.
- Disputed infractions.
- Withdrawn infractions.
- Penalty Box occurrences.
- Repeat offenders.

Collect sufficient information to answer:

- Are businesses making offers?
- Are customers claiming them?
- Are commitments being fulfilled?
- Are businesses continuing to subscribe?
- Are existing users introducing new users?
- Are we achieving meaningful local marketplace participation?
- Is the product profitable?

Do not expose complicated analytics to customers or businesses.

## 17. Deliberately Out of Scope

Do not build:

- Customer payment processing.
- Shopping carts.
- Escrow.
- Merchant payouts.
- Transaction commissions.
- Comprehensive restaurant reservation management.
- Comprehensive appointment scheduling.
- Hotel booking management.
- POS integrations.
- Inventory management.
- Internal messaging.
- CRM.
- Marketing automation.
- Social media publishing integrations.
- Public reviews or ratings.
- Social networking.
- Loyalty programs.
- Gamification.
- Delivery management.
- Advertising platforms.
- Enterprise subscription structures.
- Complex customer-facing analytics.
- AI functionality without a demonstrated need.
- Native mobile applications for the initial release.

Last Call is not intended to replace any existing business system.

A business should be able to use Last Call alongside whatever systems and processes it already uses.

## 18. Validation Scenarios

Validate actual end-to-end functionality.

### Scenario 1: First Business

A restaurant owner discovers Last Call, creates an account, subscribes and configures their business location and accepted payment methods.

The owner publishes an offer for two available tables tonight and shares the offer through a text message.

The offer is publicly accessible without authentication.

### Scenario 2: Customer Claim

A customer receives the shared offer.

The customer views the offer, verifies their identity and claims one table.

The customer receives confirmation.

The restaurant receives notification.

Remaining availability decreases from two tables to one.

The returning customer can claim future offers without repeating the registration process.

### Scenario 3: Proximity

Customers configure home and work locations with different search radii.

Publish offers at varying distances from those locations.

Validate that discovery and notification targeting respect the customer's selected locations and radii.

Validate that customers can change their search location and proximity directly from discovery.

### Scenario 4: Simultaneous Claims

Multiple customers attempt to claim the final available table simultaneously.

Only the available capacity can be successfully claimed.

Unsuccessful customers receive an appropriate response.

### Scenario 5: Cancellation

A customer cancels a confirmed commitment before the cancellation deadline.

Availability is restored if the offer remains valid.

The business receives notification.

Another customer claims the newly available capacity.

### Scenario 6: Expiration

An offer reaches its claim deadline.

New claims are prevented.

The offer disappears from active discovery.

Existing confirmed commitments remain accessible.

The public offer URL clearly indicates that the offer has expired.

### Scenario 7: No-Show and Penalty Box

A business reports a customer no-show.

The customer receives notification and can dispute the report.

Validate warning progression, strike expiration, penalty enforcement, dispute resolution and automatic reinstatement.

Validate accountability against businesses that fail to honor confirmed commitments.

### Scenario 8: Permanent Storefront

A business shares its storefront QR code.

Publish, fulfil and expire multiple offers.

The QR code continues to resolve to the same storefront and displays only currently available offers.

### Scenario 9: Subscription Lifecycle

Validate successful subscriptions, cancellations, failed payments and expired entitlements.

Confirm that a business without an active subscription cannot publish offers or receive new commitments but can manage existing confirmed commitments.

### Scenario 10: Mobile and Notifications

Validate the application on representative mobile devices.

Confirm:

- Offer creation using the device camera.
- Native sharing.
- Current-location discovery.
- Push notification delivery.
- Notification deep links.
- Email fallback.
- Persistent authentication.
- Functionality when location, camera or notification permissions are unavailable.
- Functionality without home-screen installation.

### Additional Validation

Validate privacy, authorization boundaries, subscription security, simultaneous availability changes, prohibited actions, administrative functionality and organic growth measurement.

Evaluate whether the primary user experience actually meets the stated simplicity objectives.

## 19. Architecture and Implementation

The requirements above define the intended product, functionality, experience and business outcomes.

They do not prescribe the architecture, database schema, APIs, technology selection or implementation methodology.

Determine the appropriate architecture and implementation using your knowledge of Spine Framework and its existing capabilities.

Before introducing new functionality, establish whether the required capability already exists.

Reuse existing capabilities wherever appropriate.

Where gaps exist, determine whether they represent application-specific requirements or legitimate reusable framework capabilities.

Do not introduce unnecessary abstractions or expand the framework merely to accommodate speculative future requirements.

Last Call must remain an independent, purpose-built application.

Identify and document material assumptions, unresolved product decisions, implementation gaps and tradeoffs.

Validate the completed application rather than assuming successful implementation equates to successful execution.

Capture actionable feedback arising from the build.

## 20. Definition of Success

A business owner immediately understands why Last Call exists.

The business can create and share an offer in seconds.

Customers discover opportunities geographically relevant to them.

Customers can claim those opportunities with minimal friction.

Businesses and customers honor their commitments.

Businesses generate value substantially greater than their monthly subscription cost.

Normal application usage introduces new businesses and customers to Last Call.

The application is inexpensive to operate and requires minimal ongoing administration.

Above all, Last Call remains focused on solving exactly one problem:

**I have something available that will otherwise go unsold. Help me sell it before the opportunity disappears.**

Everything else is secondary.
