---
title: "Build prompt — Jason's Hikes (reference corpus)"
status: active
kind: plan
class: point-in-time
describes:
  npm_version: "0.10.3"
  commit: "949dbbef"
provenance:
  - { kind: doc, ref: "Provenance corpus for SPINE-FACTORY-BUILD — its embedded step protocol (Did / Verified / Doc-skill gaps / Notes for next run) is the ancestor of the *-INSTALL-LOG.md format", label: observed }
---

Jason's Hikes — Application Requirements
Overview
Create Jason's Hikes, a community website and application that brings people together through hiking, outdoor adventures, and social activities.
Jason's Hikes is an established community where people organize hikes, camping trips, dinners, parties, and other activities. The application should make it easy for people to discover activities, participate in them, communicate with other members, and build friendships.
It should also make organizing and managing the community simple for Jason and other authorized organizers.
The goal is to create a welcoming, engaging online home for Jason's Hikes. Work
incrementally: complete ONE logical step at a time, verify it, record it,
then move to the next. Do not batch steps.

### Step N — <step name>
- **Did:** what you actually did (commands run, files created/edited)
- **Verified:** how you confirmed success (exact command/output/check)
- **Doc/skill gaps:** every place a skill, or
  shipped docs were missing, wrong, or ambiguous — cite the file/section,
  quote what it said, state what you had to figure out instead, and
  suggest the one-line fix. Write "none" if truly none.
- **Notes for next run:** anything that would make a repeat install
  effortless

Append immediately after each step — if the session crashes, this file
is the record of progress. Never echo secrets (keys, tokens, passwords)
to the transcript OR to this file.


1. Community Website
The website is the public face of Jason's Hikes.
Visitors should immediately understand what Jason's Hikes is, what kinds of activities the community organizes, and how they can participate.
The public website should include:
* An inviting homepage featuring upcoming activities, photographs, and community information.
* An activities section with upcoming hikes, adventures, and social events.
* A calendar of scheduled activities.
* Detailed pages for individual activities.
* Information about Jason's Hikes and its community.
* Articles, announcements, and trip reports.
* Photographs from past activities.
* A clear path for new people to register and join.
Visitors should be able to explore public content without creating an account.
The website should convey the personality of an active, friendly outdoor community.

2. Membership and Profiles
People can register, sign in, and become members of Jason's Hikes.
Members have profiles containing:
* Name.
* Profile photograph.
* Location.
* Short biography.
* Upcoming activities.
* Activity participation history.
Members should be able to update their profiles, discover activities, RSVP, participate in discussions, and interact with the community.
There are three general types of users:
Members participate in activities and discussions.
Organizers create and manage activities, coordinate attendance, and communicate with participants.
Administrators manage the community, members, organizers, content, and overall website.
Administrators should be able to invite people, manage membership, and assign organizer responsibilities.

3. Activities and Events
Activities are the heart of Jason's Hikes.
Organizers should be able to create, publish, edit, cancel, and manage activities.
Each activity should include:
* Title and description.
* Activity type.
* Date and start/end time.
* Location and meeting instructions.
* Map showing the meeting location.
* Organizer information.
* Featured photograph.
* Additional photographs where appropriate.
* Attendance information.
* RSVP options.
* Participant discussion.
* Public or members-only visibility.
* Optional attendance capacity.
*
Hiking Activities
Hikes should support additional information, including:
* Trail or destination.
* Distance.
* Elevation gain.
* Difficulty.
* Expected duration.
* Meeting and parking instructions.
* Day hike, overnight, or multi-day classification.
* Other useful preparation information.
*
Social Activities
Support dinners, parties, celebrations, happy hours, and other social gatherings.
These events should be just as easy to organize and attend as hikes.

Other Activities
Support camping trips, meetings, workshops, and other community activities without requiring hiking-specific information.

Related Activities
Activities can be connected to one another.
For example, a Saturday morning hike may have an optional lunch afterward.
Members should be able to see the relationship between these activities and RSVP to each independently.
Similarly, a multi-day camping trip might include multiple associated activities.

4. RSVP and Attendance
Members should be able to respond to activities with:
* Going
* Maybe
* Not Going
Members can change their RSVP.
Activity pages should show attendance counts and participating members where appropriate.
Organizers should have a clear attendance view showing who is going, who might attend, and how many spaces remain when attendance is limited.
RSVP interactions should be quick and intuitive, particularly on mobile devices.

5. Activity Calendar
Provide a calendar showing upcoming community activities.
Members should be able to:
* Browse activities by month.
* Switch between calendar and list views.
* Filter by activity type.
* Open activity details.
* See which activities they've RSVP'd to.
* View past and upcoming activities.
The calendar should be a central part of the experience, helping members understand what's happening in the community.

6. Community Discussions
Members should be able to communicate before and after activities.
Each activity should have a discussion area where participants can ask questions, coordinate plans, and share experiences.
For example:
* Is the trail dog-friendly?
* Does anyone want to carpool?
* What equipment should I bring?
* Is the hike suitable for beginners?
* Does anyone have photographs from Saturday?
Also provide a general community discussion area for conversations that aren't associated with a particular activity.
Members should be able to write comments, respond to discussions, and share photographs or attachments where appropriate.
Organizers and administrators should be able to moderate content.

7. Photographs and Community History
Jason's Hikes is about shared experiences, not just upcoming events.
Past activities should remain accessible so members can revisit adventures, conversations, and photographs.
Support:
* Activity photo galleries.
* Photographs contributed by members.
* Browsing past activities.
* Descriptions and discussions from completed activities.
* Community photographs featured throughout the website.
The application should gradually become a record of the community's experiences.

8. Articles and Announcements
Provide a way for authorized contributors to publish community content.
This includes:
* News and announcements.
* Trip reports.
* Hiking advice.
* Community stories.
* General articles.
Authors should be able to create drafts, edit content, add photographs, categorize articles, and publish them.
Published articles should be easy to discover and read.

9. Invitations and Communications
Organizers and administrators should be able to invite new people to join Jason's Hikes.
Members should receive useful notifications about:
* Membership invitations.
* Upcoming activities they're attending.
* Changes to activity details.
* Activity cancellations.
* Important community announcements.
Members should have reasonable control over their notification preferences.
Communications should keep people informed without overwhelming them.

10. Community Administration
Jason and authorized organizers need an intuitive way to operate the community.
Administration should include:
* Member management.
* Organizer responsibilities.
* Activity creation and management.
* RSVP and attendance management.
* Community announcements.
* Articles and photographs.
* Discussion moderation.
* Community information and website content.
Routine tasks should be simple enough for someone without technical experience.
Creating a hike, for example, should be straightforward and require only the information relevant to that activity.

11. Design and User Experience
Jason's Hikes should feel like a modern consumer application, not a business management system.
The experience should be warm, welcoming, and visually engaging, reflecting the outdoor and social nature of the community.
Emphasize:
* Beautiful hiking and outdoor photography.
* Attractive activity cards.
* Easy-to-use calendars.
* Clear activity details.
* Simple registration and login.
* Fast, intuitive RSVP interactions.
* Readable discussions.
* Engaging member profiles.
* Clean navigation.
* Accessible, responsive design.
Mobile usability is especially important.
Members will often access the application while traveling, preparing for an activity, or participating in an outing.
The experience should work exceptionally well on phones, tablets, and desktop computers.

12. Scope
This application serves Jason's Hikes as a single community.
It is not a platform for other organizations to create and operate their own independent communities.
We do not need:
* Multiple independently managed communities.
* Separate community websites.
* A marketplace of hiking groups.
* Cross-community membership management.
* Paid subscriptions or ticketing.
* GPS navigation or trail recording.
The focus is on delivering an excellent experience for Jason's Hikes and its members.

13. Definition of Success
The completed application should support the following real-world experience.

A new visitor
A person hears about Jason's Hikes and visits the website.
They learn about the community, browse upcoming activities, view photographs from previous outings, and decide to join.
They register, create a profile, and become a member.

A participating member
A member signs in and sees upcoming hikes and social events.
They find a Saturday hike, read the details, check the meeting location, and RSVP.
They see who else is attending and ask a question in the activity discussion.
They notice an optional lunch afterward and RSVP to that as well.
Both activities appear in their upcoming activities.
After the hike, they return to share photographs and participate in the discussion.

An organizer
Jason signs in to organize a weekend hike.
He creates the activity, enters the details, adds a photograph, and publishes it.
Members discover the hike and begin responding.
Jason reviews attendance, answers questions, and updates the meeting instructions.
Members are informed of relevant changes.
After the event, the activity and its photographs remain part of the community's history.

An administrator
An administrator invites a new member, assigns organizer responsibilities, publishes a community announcement, and manages content.
They can maintain the community without needing technical assistance.

Expected Outcome
Deliver a complete, functional, polished Jason's Hikes application.
The public website, member experience, activity management, calendar, RSVPs, discussions, photographs, articles, invitations, and administration should work together as one cohesive product.
Use the original Jason's Hikes application as a reference for its existing capabilities and intended experience.
Test the complete visitor, member, organizer, and administrator workflows against the working application.
Report what has been delivered, what has been verified, and any remaining limitations.
The objective is simple: make Jason's Hikes a great place to discover adventures, organize activities, and maintain an active community of friends.

Upon completing a numbered step please report what you did, and list every place where the docs or skill were missing, wrong, or ambiguous - in JASONS-HIKES-BUILD-NOTES.md.

You are only to know what is in the install, this project and this thread. No references or inferences to other projects.
