---
title: "Build prompt — Art Mojo 3 (reference corpus)"
status: active
kind: plan
class: point-in-time
describes:
  npm_version: "0.10.3"
  commit: "949dbbef"
provenance:
  - { kind: doc, ref: "Provenance corpus for SPINE-FACTORY-BUILD — its section-0 working protocol is the origin of GAPS.md + BUILD-LOG.md", label: observed }
---

# Art Mojo — Product Requirements

## 0. Working protocol (read first)

**Keep a written working plan.** Maintain a `BUILD-LOG.md` file at the project root. Before beginning each piece of work, record what you are about to do next and why. After completing it, record the outcome and any deviation from the plan. Keep this log current throughout the build — it is part of the deliverable.

**Record gaps as they happen.** Whenever you cannot complete a requirement because of a gap in the platform, its guidance, or its documentation, add an entry to a `GAPS.md` file at the project root with:

- **What you were trying to do** — the requirement being implemented.
- **What was missing or wrong** — a missing capability, a missing or incorrect piece of documentation, a missing skill or procedure, or platform behavior that conflicted with the requirement.
- **Severity** — fully blocked, or worked around.
- **What you did instead** — the workaround or alternative you implemented, and where it lives.
- **What should have existed** — the capability, documentation, or guidance that would have let you meet the requirement directly.

Do not defer gap recording to the end; log each gap when you hit it. `GAPS.md` is part of the deliverable even if it ends up empty.

**Do not modify platform-provided code.** The `.framework/` directory is strictly read-only: never create, edit, rename, move, or delete anything inside it, for any reason. Treat all other code provided by the application platform as read-only as well; if you are unsure whether a file is platform-provided or project-owned, treat it as platform-provided. If a platform limitation prevents you from meeting a requirement, implement the requirement entirely in project-owned code and record the limitation in `GAPS.md` — never patch or work around platform code by editing it.

## 1. What we are building

Art Mojo is a crowdfunding-based fine-art publishing marketplace that enables independent artists to create and sell limited-edition reproductions of their original artwork without upfront production costs.

Traditional art publishing requires artists to invest in producing inventory before knowing whether it will sell. Art Mojo eliminates that risk by selling the entire edition before producing it.

Artists create campaigns offering a fixed quantity of limited-edition prints at a price they determine. Buyers discover artwork and commit to purchasing prints during a six-day campaign.

If the entire edition sells, the campaign tips. Art Mojo collects the funds, produces the prints, ships them to buyers, and pays the artist.

If the entire edition does not sell, the campaign fails. No artwork is produced, and buyers are never ultimately charged.

Art Mojo makes money in two ways:

- Markup on the cost of producing the limited edition.
- A marketplace commission on the total campaign sales.

Art Mojo is both a consumer-facing marketplace and an operational system for running an art publishing business.

## 2. People and roles

### Visitors

Visitors can browse artwork, discover artists, explore campaigns, and learn how Art Mojo works **without registering or signing in**. Every public page described in this document must be reachable directly by URL by an unauthenticated visitor.

### Registered users

Registered users can purchase artwork, manage their personal information, maintain shipping addresses, review their purchases, and track orders.

### Artists

Registered users can establish an artist profile and create campaigns.

Artists can manage their profiles, artwork, campaigns, campaign performance, production progress, earnings, and payments.

An artist is also able to purchase artwork from other artists through the same user account.

### Art Mojo operators

Art Mojo operators manage the marketplace, artist relationships, campaign approval, pricing configuration, production, fulfillment, customer service, and financial operations.

Art Mojo is a single marketplace. Artists are participants in that marketplace, not operators of independent marketplaces.

Artists must not have access to another artist's private information, unpublished campaigns, financial records, or operational information. Buyers must not have access to other buyers' information or to any operational or financial internals.

## 3. Administrative pricing configuration

The production pricing engine is a core component of Art Mojo. It must accurately estimate the complete cost of producing and fulfilling a limited edition before an artist launches a campaign.

Art Mojo administrators must be able to manage every significant production cost and commercial parameter without requiring software changes.

Configuration changes must flow through to campaign pricing calculations for campaigns still in development.

### 3.1 Print media catalog

Administrators can create, edit, activate, and deactivate print media.

Each medium should include:

- Name.
- Public description.
- Representative image.
- Material type, such as fine-art paper or canvas.
- Roll width in inches.
- Roll length in feet.
- Purchase cost per roll.
- Inbound shipping cost per roll.
- Required unprintable border along each edge of the roll.
- Ink cost per printed square foot, with the ability to override the global ink cost.
- Availability status.

Calculate and display:

- Total landed roll cost.
- Total square footage of the roll.
- Landed cost per square foot.
- Usable print width after accounting for roll-edge borders.

The landed cost is the purchase price of the roll plus the cost of shipping it to the production facility.

The artist should only see active media and the information relevant to selecting a print material.

### 3.2 Print size catalog

Administrators maintain a catalog of supported print sizes.

Each size includes:

- Display name.
- Artwork image width.
- Artwork image height.
- Aspect ratio.
- Orientation.
- Top, left, and right border width.
- Bottom border width.
- Production gutter required between prints.
- Availability status.

The bottom border may be larger than the other borders to accommodate signatures, edition numbering, or presentation requirements.

Distinguish three sets of dimensions:

**Image dimensions:** The actual printed artwork.

**Trim dimensions:** The finished physical print, including its borders.

**Production dimensions:** The space required to produce the print, including the trimming gutter.

Calculate:

- Trim width = image width + left border + right border.
- Trim height = image height + top border + bottom border.
- Production width = trim width + production gutter.
- Production height = trim height + production gutter.

Only offer artists print sizes compatible with the aspect ratio and orientation of their original artwork. Administrators configure the aspect-ratio compatibility tolerance (a percentage) that determines whether an artwork and a print size are considered compatible; the same tolerance must be applied consistently everywhere compatibility is evaluated.

Do not distort or automatically crop artwork to fit a print size.

Validate that the selected print size can physically be produced on the selected medium.

### 3.3 Photography and artwork ingestion

Administrators configure the costs associated with obtaining a production-quality representation of the original artwork.

Include:

- Photography or digitization cost per original artwork.
- Cost of shipping the original artwork to the production facility.
- Cost of returning the original artwork to the artist.
- Any additional artwork-ingestion costs.

These are generally campaign-level costs rather than costs incurred for every print.

The application must accommodate campaigns where an artist already has a suitable production-quality digital image, allowing unnecessary photography and shipping charges to be excluded.

Art Mojo operators determine whether supplied artwork is suitable for production.

### 3.4 Production waste

Administrators configure an expected production waste percentage.

This accounts for test prints, printer calibration, damaged prints, quality-control failures, and other normal production losses.

This allowance is separate from the geometric waste calculated when arranging prints on rolls of media.

The system must calculate both:

- Material consumed because of the physical print layout.
- Additional production requirements arising from the configured waste allowance.

Waste allowance must not increase the number of sellable prints in the limited edition.

Any surplus or rejected prints must be controlled through the production process.

### 3.5 Ink

Administrators configure the default ink cost per printed square foot.

Allow individual media to override the default where appropriate.

Ink costs should be calculated using the reproduced artwork's image dimensions and the expected production quantity, not the dimensions of the original artwork or the entire area of consumed media.

Account for additional ink consumed by expected production waste.

### 3.6 Prepress

Administrators configure:

- Estimated prepress time per campaign.
- Prepress hourly labor rate.

Prepress includes preparing the digital artwork, color correction, resizing, color management, production file preparation, and other necessary setup activities.

Calculate the total estimated prepress cost based on configured time and rate.

Treat this as a campaign-level expense unless additional work is explicitly required.

### 3.7 Printing

Administrators configure:

- Printer setup time per campaign.
- Estimated printing time.
- Printing time measurement basis, such as minutes per square foot or minutes per print.
- Printer operating rate per hour.
- Additional operator labor rate where applicable.

The printer operating rate may account for equipment depreciation, maintenance, electricity, facility overhead, and other costs of running the printer.

Calculate total estimated printing time and total printing cost for the complete production run.

The calculation must respond to changes in print dimensions, quantity, media, and expected waste.

Avoid charging twice for costs already included in another configured rate.

### 3.8 Trimming

Administrators configure:

- Estimated trimming time per print.
- Trimming hourly labor rate.

Calculate the total trimming time and cost for the expected production quantity.

### 3.9 Packaging

Administrators configure:

- Estimated packaging time per print or shipment.
- Packaging hourly labor rate.
- Box or shipping tube cost.
- Protective packaging material costs.
- Any additional per-shipment handling costs.

Allow different packaging costs for different print dimensions or media where necessary.

Calculate:

- Total estimated packaging time.
- Total packaging labor cost.
- Total packaging material cost.
- Total packaging cost.

Distinguish the physical cost of packaging artwork from the fixed payment processing fee.

### 3.10 Shipping finished artwork and taxes

Administrators configure how outbound shipping costs are handled.

Support estimated shipping costs based on package size and destination, and the ability to charge shipping separately to buyers.

Shipping revenue and shipping expense must be tracked separately from artwork revenue.

The application must ensure that fulfillment costs are accounted for rather than inadvertently reducing Art Mojo's publishing margin or the artist's expected earnings.

Where shipping cannot be calculated before the buyer supplies a destination, make the applicable shipping policy clear.

Administrators configure how sales tax is estimated and collected, including the tax rate or rates applied. Taxes collected are pass-through funds, never marketplace revenue.

### 3.11 Art Mojo publishing markup

Administrators configure the markup applied to the total estimated production cost.

This determines the amount Art Mojo charges for producing and fulfilling the edition.

For example, a production cost of $500 with a 100% markup results in an Art Mojo publishing charge of $1,000.

Clearly distinguish percentage markup from a price multiplier and gross margin.

The publishing charge is covered by successful campaign proceeds. It is not an upfront expense paid by the artist.

Display the publishing charge for the entire edition and the publishing charge per sellable print.

### 3.12 Artist minimum pricing

Administrators configure a minimum artist pricing multiplier or markup.

This is used to recommend a minimum retail selling price based on Art Mojo's publishing charge per print.

The recommended price must account for payment processing fees, marketplace commission, and the configured artist earnings requirements.

Administrators should be able to distinguish between:

- The absolute minimum permitted selling price.
- The recommended minimum selling price.
- The artist's chosen selling price.

The absolute minimum must prevent campaigns from being launched with insufficient funds to cover publishing charges, payment processing fees, marketplace commission, and any required minimum artist compensation.

Artists should be encouraged to price their artwork according to its perceived value, audience, reputation, and desirability rather than simply applying a markup to production costs.

The artist can choose to sell prints above the recommended price.

### 3.13 Payment processing

Administrators configure:

- Fixed payment processing fee per transaction.
- Percentage payment processing fee.

Calculate estimated payment processing costs for each campaign.

For planning purposes, assume one transaction per print unless a different order assumption is configured.

During actual campaign execution, calculate and reconcile payment processing fees against actual transactions.

A buyer purchasing multiple prints in one transaction should not be treated as having incurred multiple fixed transaction fees.

### 3.14 Marketplace commission

Administrators configure Art Mojo's marketplace commission as a percentage of campaign artwork sales.

Marketplace commission is separate from Art Mojo's publishing markup.

The commission is calculated against the applicable campaign revenue.

### 3.15 Pricing configuration management

Administrators must be able to:

- Review and change pricing configuration.
- Activate and deactivate media and print sizes.
- Preview the effect of pricing changes.
- Calculate hypothetical campaign economics.
- See which pricing parameters were used for an existing campaign.
- Review historical pricing configurations.

Every pricing parameter must have a clearly defined unit and calculation basis.

Do not hardcode production costs, labor rates, waste percentages, markups, commissions, tolerances, or tax rates.

Provide a complete demonstration pricing configuration using clearly identified illustrative values.

## 4. Campaign production calculator

The campaign production calculator combines administrative pricing configuration with the artist's selected artwork, medium, print dimensions, and edition quantity.

Its purpose is to calculate the complete economics of producing the edition.

### 4.1 Original artwork

The artist provides:

- Original artwork width.
- Original artwork height.
- Artwork orientation.

Determine the aspect ratio of the original artwork.

Use this information, together with the configured compatibility tolerance, to identify compatible print sizes from the administrative print size catalog.

### 4.2 Production quantity

The artist selects the number of sellable prints in the limited edition.

Calculate the expected production quantity using the edition quantity and configured waste allowance.

The production quantity must be an appropriate whole number.

The sellable edition quantity remains fixed and is not increased by the waste allowance.

### 4.3 Print layout optimization

Determine the most economical way to arrange the required production quantity on the selected roll of media.

Evaluate both normal and 90-degree rotated orientations.

For each orientation, calculate:

- Available printable roll width.
- Number of prints that fit across the roll.
- Number of rows required.
- Total roll length consumed.
- Total physical media consumed.
- Unused media across the roll.
- Unused media caused by incomplete rows.
- Media utilization percentage.
- Material cost.

Account for image dimensions, trim borders, production gutters, roll-edge borders, and finite roll length.

Reject orientations that cannot physically fit on the selected roll.

If production requires multiple rolls, account for roll transitions and unusable remaining material.

Choose the orientation that minimizes the total material cost of producing the complete edition.

Do not choose an orientation based solely on unused width. An orientation with more unused width may still consume less media overall.

Administrators should be able to see a visual representation of the selected production layout.

### 4.4 Media cost

Calculate total material cost based on the selected production layout and landed media cost.

Include all material consumed, not just the physical area occupied by printed artwork.

Avoid treating unused roll width or incomplete rows as free material.

### 4.5 Ink cost

Calculate the total printed image area.

Calculate ink cost based on total expected printed area and the applicable ink cost per square foot.

### 4.6 Total production cost

Calculate and itemize:

- Photography and artwork ingestion.
- Original artwork transportation.
- Print media.
- Ink.
- Prepress labor.
- Printer operation.
- Printing labor.
- Trimming labor.
- Packaging labor.
- Packaging materials.
- Outbound shipping costs covered by the publishing operation.
- Any additional configured production expenses.

Account for waste in the appropriate cost components without charging for the same waste twice.

Display the total estimated production cost and production cost per sellable print.

### 4.7 Publishing charge

Apply Art Mojo's configured publishing markup to the production cost.

Calculate:

- Total production cost.
- Art Mojo publishing charge.
- Publishing charge per sellable print.
- Art Mojo's estimated publishing gross profit.

The publishing charge is revenue to Art Mojo. It is not itself gross profit.

Publishing gross profit is the publishing charge minus the underlying production and fulfillment costs.

### 4.8 Recommended artist price

Calculate the recommended minimum selling price based on the publishing charge per print and the configured artist pricing policy.

Account for payment processing fees and marketplace commission.

Display the recommended price to the artist and allow them to enter a higher selling price.

Prevent submission of campaigns below the absolute permitted price.

### 4.9 Campaign economics

Once the artist enters a selling price, calculate:

**Gross campaign artwork sales**

Selling price multiplied by sellable edition quantity.

**Estimated payment processing fees**

Estimated fixed transaction fees plus percentage-based fees.

**Art Mojo marketplace commission**

Gross campaign artwork sales multiplied by the configured marketplace commission percentage.

**Art Mojo publishing revenue**

The publishing charge calculated from production costs and the configured publishing markup.

**Art Mojo total revenue**

Publishing revenue plus marketplace commission.

**Art Mojo estimated gross profit**

Art Mojo total revenue minus the production costs that Art Mojo is responsible for covering.

**Artist earnings**

Gross campaign artwork sales minus publishing charges, marketplace commission, payment processing fees, and any explicitly disclosed artist-borne costs.

**Artist earnings per print**

Total artist earnings divided by the sellable edition quantity.

Taxes, separately charged shipping, refunds, and other pass-through funds must be accounted for separately.

Ensure that the financial breakdown reconciles to the smallest currency unit: gross campaign sales must equal the sum of every deduction plus artist earnings, with no unaccounted remainder.

### 4.10 Administrative campaign economics view

Every campaign must have an internal financial view showing:

- Original artwork specifications.
- Selected print specifications.
- Edition quantity.
- Expected production quantity.
- Selected print layout.
- Material utilization.
- Estimated material consumption.
- Every applicable pricing input, captured as the values in effect at the time the calculation was made.
- Itemized production costs.
- Publishing charge.
- Recommended retail selling price.
- Actual chosen retail selling price.
- Estimated payment processing fees.
- Marketplace commission.
- Expected Art Mojo revenue.
- Expected Art Mojo gross profit.
- Expected artist earnings.

After production, administrators should be able to record actual costs and compare estimated economics with actual results.

## 5. Artist profiles

Artists establish a public profile containing:

- Artist name.
- Profile photograph.
- Biography.
- Artist statement.
- Location.
- Website and social links.
- Gallery of representative artwork.
- Current campaigns.
- Previous campaigns.

Artists manage their own profiles.

Artist information that is not intended for public consumption, such as contact details and payout information, must remain private.

Public artist pages must be reachable by unauthenticated visitors, should be visually compelling, shareable, and discoverable through search engines.

## 6. Artist campaign builder

The campaign builder must make a relatively complex art publishing process feel simple.

The artist should not need to understand production layouts, material waste, printer operating costs, or payment processing formulas.

Guide the artist through the following steps.

### Step 1 — Artwork

Provide:

- Artwork title.
- Artwork image.
- Original artwork description.
- Original artwork medium.
- Original artwork width and height.
- Relevant artwork details.
- Whether a production-quality digital image is available.

Determine the artwork aspect ratio and orientation.

### Step 2 — Print medium

Display available print media from the administrative media catalog.

Provide descriptions that help artists understand the differences between the available materials.

Allow the artist to select their preferred medium.

### Step 3 — Print size

Display compatible print sizes from the administrative print size catalog.

Only offer sizes that preserve the artwork's aspect ratio (within the configured tolerance) and can be produced using the selected medium.

Clearly communicate:

- Printed image dimensions.
- Finished physical print dimensions.
- Border treatment.
- Orientation.

Help artists understand what the buyer will receive.

### Step 4 — Limited-edition quantity

Allow the artist to choose the number of prints in the edition.

As the artist changes the quantity, recalculate the production economics.

The quantity should influence the publishing charge per print because fixed costs are distributed across the edition and different quantities result in different production layouts.

The artist should be able to experiment with quantities to understand how edition size affects pricing and earnings.

### Step 5 — Price and earnings

Present the artist with a straightforward pricing experience.

Display:

- Limited-edition quantity.
- Publishing cost per print.
- Recommended minimum selling price.
- Artist's chosen selling price.
- Total campaign sales goal.
- Estimated artist earnings per print.
- Estimated total artist earnings if the campaign succeeds.

Provide an understandable breakdown of deductions and fees.

Do not expose confidential internal production costs or Art Mojo's detailed operating margins to the artist.

Make it clear that the artist does not need to pay the publishing charge upfront.

As the artist changes the selling price, immediately recalculate the campaign sales goal and expected earnings.

The artist should be able to freely experiment with print media, dimensions, edition quantities, and prices before deciding how to structure their campaign.

Changing a previous selection must recalculate every dependent value.

Never allow outdated production estimates or pricing calculations to remain attached to changed campaign specifications.

### Step 6 — Campaign story

Allow the artist to create a compelling public presentation of the artwork.

Include:

- Campaign title.
- Campaign description.
- Story behind the artwork.
- Supporting images.
- Information about the limited edition.
- Relevant artist information.

Provide a preview of how the campaign will appear to buyers.

### Step 7 — Submission

Allow the artist to review the complete campaign, confirm the commercial terms, and submit it to Art Mojo for approval.

The artist should see the estimated amount they will earn if the campaign sells out.

Artists can save drafts and return to them later.

Artists can revise campaigns when Art Mojo requests changes.

## 7. Campaign review and scheduling

Art Mojo operators review submitted campaigns before publication.

Review:

- Artist information.
- Artwork suitability.
- Artwork image quality.
- Print specifications.
- Production feasibility.
- Campaign presentation.
- Campaign economics.
- Proposed selling price.
- Expected publishing revenue.
- Expected artist earnings.

Operators can approve a campaign, request changes, or reject it.

Artists must be informed of requested changes and rejection reasons.

Approved campaigns are scheduled for launch.

Campaigns run Monday through Saturday, using a configured marketplace timezone (the demonstration configuration uses America/Chicago).

Campaigns should launch and expire automatically according to their scheduled dates and the marketplace timezone.

Preserve the approved campaign specifications, edition quantity, selling price, and financial assumptions as a fixed record of the approved terms.

If pricing configuration changes while a campaign is still being developed, update its estimates and require the artist to review the new economics.

Once a campaign is approved and financially committed, future administrative pricing changes must not silently change the approved terms.

## 8. Public marketplace

Build an image-forward public marketplace that places artwork at the center of the experience.

Every marketplace page must be reachable directly by URL without an account or sign-in.

Include:

- Home page.
- Active campaigns.
- Upcoming campaigns.
- Successfully funded campaigns.
- Artist discovery.
- Individual artist profiles.
- Individual campaign pages.
- How Art Mojo works for buyers.
- How Art Mojo works for artists.
- Registration and authentication.

Allow visitors to discover artwork through meaningful browsing, searching, and filtering.

Each campaign page should communicate:

- Artwork and supporting images.
- Artist identity.
- Artwork story.
- Print medium.
- Print dimensions.
- Limited-edition quantity.
- Selling price.
- Number of prints reserved.
- Number of prints remaining.
- Campaign funding progress.
- Campaign deadline.
- Current campaign status.
- Expected fulfillment information.

Make campaign and artist pages easy to share through direct links and social media, including appropriate page titles, descriptions, and preview images when links are shared.

## 9. Buyer purchasing experience

Buyers can select and reserve available prints during active campaigns.

The purchasing experience must explain the conditional nature of the sale.

A campaign only proceeds if the entire edition sells.

Use Stripe for payment processing.

Implement a payment strategy that reliably supports the six-day, all-or-nothing funding model: buyer payment commitments must remain valid for the full campaign duration, buyers of failed campaigns must never be finally charged, and successful campaigns must have sufficient collectible funds before production begins. Document the chosen approach and why it is reliable for this duration and funding model.

Ensure that:

- The act of checking availability and reserving a print is indivisible — two buyers completing checkout at the same moment must never result in more prints reserved than exist.
- Buyers cannot purchase more prints than remain available.
- Uncompleted checkout sessions do not permanently consume inventory.
- Expired or canceled commitments release reserved prints.
- Payment results are verified reliably.
- Failed payments do not count toward successful funding.
- Failed campaigns do not leave buyers charged.
- Successful campaigns have sufficient collectible funds before production begins.
- Duplicate payment events, retried requests, or repeated webhook notifications cannot create duplicate orders or charges.

Allow buyers to purchase multiple prints where inventory permits, with a single transaction covering the whole purchase.

Collect shipping information and calculate applicable taxes and shipping charges.

Clearly communicate all charges before purchase.

Provide buyers with a personal account area containing reservations, campaign purchases, payment status, production progress, shipping status, tracking information, and purchase history.

## 10. Campaign lifecycle

Define a single authoritative set of campaign states and the permitted transitions between them, covering at minimum:

- Draft.
- Submitted for review.
- Changes requested.
- Approved.
- Scheduled.
- Live.
- Funding complete.
- Payment reconciliation.
- Successfully funded.
- Failed.
- Artwork ingestion.
- Prepress.
- Printing.
- Quality control.
- Packaging.
- Shipping.
- Fulfilled.
- Artist payment pending.
- Artist paid.
- Closed.
- Canceled or exceptional circumstances.

Appropriate actions must be available to artists, buyers, and Art Mojo operators according to the campaign's current state.

Do not permit invalid transitions. Every transition must be recorded so the campaign's history is auditable.

A campaign that reaches its reservation target but has outstanding payment problems must not automatically enter production.

A campaign that fails to achieve its funding target must close without triggering production or artist payments.

Communicate relevant campaign changes to artists and buyers.

## 11. Production operations

Once a campaign is successfully funded and payments are reconciled, create the operational work required to produce and fulfill the edition.

Art Mojo operators need to manage:

### Artwork ingestion

Receive the original artwork or production-quality digital file.

Track receipt, photography or digitization, artwork condition where applicable, and return shipment of the original.

### Prepress

Prepare the production files.

Confirm dimensions, print layout, color management, and production readiness.

### Printing

Provide the production team with:

- Required media.
- Print specifications.
- Production quantity.
- Sellable edition quantity.
- Recommended print layout.
- Estimated material consumption.
- Expected production time.

Allow operators to record actual material consumption, printing time, and production problems.

### Quality control

Track accepted prints, rejected prints, and required reprints.

Prevent more prints than the declared edition quantity from being distributed as valid limited-edition prints.

### Edition numbering

Assign a unique edition number to each accepted sellable print.

For example, an edition of 50 prints should have identifiable edition numbers from 1/50 through 50/50.

Track edition numbers against fulfilled buyer orders. An edition number must never be assigned to more than one buyer order.

### Packaging and shipping

Manage the packaging and shipment of buyer orders.

Support:

- Shipping addresses.
- Order quantities.
- Assigned edition numbers.
- Package information.
- Shipping carrier.
- Tracking number.
- Shipping date.
- Shipment status.
- Delivery confirmation where available.

Allow individual orders within the same campaign to have different fulfillment states.

## 12. Financial operations

Art Mojo operators need a financial view across the marketplace and for individual campaigns.

Track:

- Gross artwork sales.
- Shipping revenue.
- Taxes collected.
- Payment processing fees.
- Refunds.
- Publishing revenue.
- Marketplace commission.
- Estimated production costs.
- Actual production costs.
- Estimated gross profit.
- Actual gross profit.
- Artist earnings.
- Outstanding artist payments.
- Completed artist payments.

Distinguish revenue, expenses, pass-through funds, and amounts owed to artists.

Artists are paid after their successful campaigns have been produced and shipped.

Provide a controlled process for approving and recording artist payouts.

Prevent duplicate payouts.

The artist should be able to view their earnings and payout history.

Maintain a traceable history of significant financial actions, adjustments, refunds, and payments.

## 13. Administrative operations

Provide Art Mojo operators with a practical internal workspace for managing the business.

Include:

- Artist management.
- Buyer management.
- Campaign review.
- Campaign scheduling.
- Live campaign monitoring.
- Successful and failed campaigns.
- Pricing configuration.
- Media catalog.
- Print size catalog.
- Hypothetical campaign pricing calculator.
- Production management.
- Order management.
- Shipping and fulfillment.
- Financial reconciliation.
- Artist payouts.
- Customer inquiries and exceptions.

Provide useful operational dashboards showing work that requires attention.

Operators should be able to identify campaigns awaiting review, upcoming launches, payment problems, production bottlenecks, outstanding shipments, and pending artist payments.

## 14. Notifications

Provide appropriate transactional notifications for:

- Registration.
- Campaign submission.
- Campaign approval.
- Requested campaign changes.
- Upcoming campaign launch.
- Campaign launch.
- Buyer reservations.
- Campaign success.
- Campaign failure.
- Payment problems.
- Production updates.
- Shipment confirmation.
- Artist payout.

Notifications should contain useful information and links to the relevant campaign, order, or account area.

## 15. Design and user experience

Art Mojo should feel like a premium contemporary art marketplace.

Prioritize large artwork imagery, clean typography, generous spacing, and an interface that does not compete visually with the artwork.

The public marketplace should feel curated and trustworthy.

The artist experience should be approachable and encouraging, especially for artists who have no experience with commercial print production.

The administrative experience should prioritize operational efficiency, transparency, financial accuracy, and exception management.

The application must work across desktop, tablet, and mobile devices.

## 16. Reliability and financial integrity

Pricing calculations must be consistent, reproducible, and verifiable: the same inputs must always produce the same outputs, and it must be possible to independently verify any figure from the stored inputs.

An administrator and an artist viewing the same campaign must be working from the same campaign economics, although their views may expose different levels of financial detail.

Protect private artwork files and production-quality assets; they must not be accessible to other artists or to the public.

Maintain appropriate access boundaries between artists, buyers, and Art Mojo operators.

Represent monetary amounts using a single defined precision (the smallest currency unit) throughout calculation and storage, and define a single documented rounding policy applied consistently in estimates and reconciliation.

All significant campaign, order, payment, production, and payout changes must be traceable.

Prevent duplicate actions and inconsistent financial states, including those caused by retried requests or repeated notifications.

Do not allow changes to current administrative pricing configuration to alter the historical economics of previously committed campaigns.

## 17. Demonstration and acceptance criteria

The `BUILD-LOG.md` and `GAPS.md` files described in the working protocol are deliverables and must be complete and current at hand-off.

Provide realistic demonstration data including multiple artists, different artwork aspect ratios, multiple print media, various print sizes, and campaigns at different lifecycle stages.

Demonstrate that:

1. An administrator can configure the complete production pricing model.
2. An unauthenticated visitor can reach the home page, an artist profile, and an active campaign page directly by URL.
3. An artist can register and establish a public artist profile.
4. An artist can create a campaign from original artwork.
5. Compatible print sizes are determined correctly, including at the boundary of the configured aspect-ratio tolerance.
6. Changing print media changes the applicable production economics.
7. Changing print dimensions changes material consumption, production time, and costs.
8. Changing edition quantity changes production layouts and per-print costs.
9. Changing the retail selling price changes projected artist earnings and marketplace commission.
10. Administrative cost changes affect new campaign calculations.
11. Previously committed campaign economics remain unchanged.
12. The pricing calculator correctly handles both print orientations.
13. The pricing calculator correctly handles incomplete production rows and multiple rolls.
14. Invalid media and print size combinations cannot be selected.
15. All financial calculations reconcile to the smallest currency unit.
16. An artist can submit a campaign for review.
17. An operator can request changes, approve, and schedule a campaign.
18. A campaign automatically launches and expires on the marketplace timezone's schedule.
19. Buyers can reserve prints without overselling the edition, including under simultaneous purchases.
20. A successful campaign proceeds through payment reconciliation and production.
21. A failed campaign closes without producing artwork or retaining buyer funds.
22. Successful campaigns proceed through production, quality control, packaging, and shipping.
23. Artists can track campaign earnings and completed payouts.
24. Administrators can compare estimated and actual campaign profitability.

Include independently verifiable pricing calculation tests.

Test changes to every configurable cost, rate, markup, commission, and tolerance to demonstrate that each affects the appropriate calculations.

Include test cases where:

- A larger edition reduces per-print production costs.
- A different roll width changes the optimal print orientation.
- The most economical orientation is not the one with the least unused roll width.
- One orientation cannot physically fit on the roll.
- Production requires multiple rolls.
- Additional waste increases production costs without increasing the sellable edition.
- A change in publishing markup changes publishing revenue.
- A change in marketplace commission changes artist earnings.
- A buyer purchases multiple prints in one transaction.
- The artist attempts to enter a financially invalid selling price.
- A campaign's estimates remain unchanged after its financial terms have been committed.
- Two simultaneous reservation attempts for the last remaining print result in exactly one success.
- The same campaign inputs recalculated at different times produce identical results.

External services requiring real credentials should operate in an appropriate demonstration or test mode that faithfully models the real service's behavior — including authorization versus capture, expirations, failures, and event retries — rather than simply simulating success.

Clearly identify any outstanding requirements for accepting real customer payments, issuing real artist payouts, or integrating physical fulfillment services.

## 18. Scope

Build a functional application that demonstrates the complete Art Mojo business model.

Do not substitute decorative interfaces, static mockups, hardcoded financial results, or nonfunctional buttons for required application behavior.

Secondary-market transactions, resale royalties, physical artwork authentication technologies, and automated marketing services are outside the scope of this release.

## 19. Definition of success

An independent artist with no experience in commercial print production should be able to turn an original piece of artwork into a professionally priced limited-edition campaign.

The artist should be able to experiment with print materials, print sizes, edition quantities, and selling prices to understand the financial implications of their decisions.

Buyers should be able to discover artwork and participate in limited-edition campaigns with confidence.

Art Mojo should have everything required to evaluate campaign viability, manage its financial exposure, coordinate production, fulfill buyer orders, and compensate artists.

The complexity of art publishing should be handled by Art Mojo so that artists can focus on creating and selling their artwork.
