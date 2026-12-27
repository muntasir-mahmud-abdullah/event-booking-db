# EventHive Event Booking System

## Project Overview
EventHive is an event discovery and booking management system that allows organizers to create and manage events while attendees can browse available events, book seats, and cancel their bookings.
The project shows relational design (primary keys, foreign keys, constraints) together with the four core SQL query types: joins, existence checks, filtering and grouping.

## Design Considerations
The EventHive database consists of three tables: `users`, `events`, and `bookings`.

### Users
- Each user has a unique email address.
- The role must be either `attendee` or `organizer`.
- The default role is `attendee`.
- Both attendees and organizers can book tickets.
- An organizer cannot book tickets for their own events.

### Events
- Each event belongs to one organizer.
- Different events can share the same title.
- Event capacity (`total_seats`) must be positive.
- Every new event starts with all seats available (`available_seats = total_seats`).
- Available seats must remain between zero and total capacity, inclusive.
- Ticket prices can be zero but cannot be negative.
- Monetary values must be stored with two decimal places.

### Bookings
- Each booking belongs to one user and one event.
- A booking must reserve at least one ticket.
- A user can book the same event multiple times.
- Both user roles can make bookings, subject to the organizer's own-event restriction.
- Every new booking starts with the `confirmed` status.
- A booking can transition from `confirmed` to `cancelled`. These are the only permitted statuses.
- Confirmed bookings reduce the event's available seats by the number of tickets booked.
- A booking must be rejected if insufficient seats are available.
- Cancelling a confirmed booking restores the reserved seats.
- Cancelled bookings remain in the database as booking history.
- Cancelled bookings are excluded from ticket sales and revenue calculations.
- The booking's `total_price` is calculated using the ticket quantity and event ticket price at the time of booking.
- Changes to an event's ticket price must not affect existing booking totals.

### General Database Rules
- All three tables have a primary key named `id`.
- All fields specified in the database design are required (`NOT NULL`).
- Each table has automatically populated `created_at` and `updated_at` timestamps.
- The `created_at` timestamp records when a row was created.
- The `updated_at` timestamp is refreshed whenever a row is modified.

## Database Tables

### Users Table
Stores account information and user roles.
Attributes:
- id (Primary Key, auto-generated)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (attendee(default) or organizer)
- created_at, updated_at

---

### Events Table
Stores information about events created by organizers.
Attributes:
- id (Primary Key, auto-generated)
- organizer_id(Foreign Key referencing users)
- title ( required)
- description (required)
- category (required)
- date (timstampz)
- location (required)
- total_seats (required, greater than 0)
- available_seats(between 0 and total_seats)
- price (required)
- created_at, updated_at

---

### Bookings Table
Stores booking informations booked by users.
Attributes:
- id (Primary Key, auto-generated)
- event_id (Foreign Key referencing events)
- attendee_id (Foreign Key referencing users)
- tickets_booked (required)
- total_price (required,price during booking)
- status (confirmed(default) or cancelled)
- created_at, updated_at

---

## Table Relationships
| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| User > Events | 1:N | N:1 | A user can have zero or more events. Each events belongs to one user as organizer. |
| Event > bookings | 1:N | N:1 | A event can have zero or more bookings. Each bookings belongs to one event. |
| Users > Bookings | 1:N | N:1 | A user can have zero or more bookings. Each bookings belongs to one user as attendee. |

---

## ERD
[EventHive Booking System ERD](https://drawsql.app/teams/muntasir-mahmud/diagrams/eventhive-2)

---

## queries.sql Explanation

All four queries are written in the queries.sql file, in order, and each one is labelled with comment.

---

### Query 1: INNER JOIN
Requirement: 
Return the booking ID, attendee’s name, event ID, event title, ticket quantity, original booking total, and status for every booking. Include cancelled bookings and order by booking ID from lowest to highest.

--- 

### Query 2: NOT EXISTS
Requirement: 
Find events that have never received a booking. An event with only cancelled bookings still has booking history. Return the event ID, title, and category in ascending event ID order.

---

### Query 3: WHERE
Requirement:
Find events in the tech category that have at least one available seat and start on or after 1 February 2027 at 09:00 in Dhaka (2027-02-01 09:00:00+06). Use this fixed cutoff even if you run the query on another day. Return the event ID, title, available seats, and price. Sort by start time, then event ID, both ascending.

---

### Query 4: GROUP BY and HAVING
Requirement:
Report only events with more than two confirmed bookings. For each qualifying event, show its ID, title, number of confirmed bookings, total tickets sold, and revenue from confirmed bookings. Keep events with the same title separate. Show the highest revenue first. If two events have the same revenue, show the smaller event ID first.

---

## Key Features
- Clean three-table design with proper keys and constraints
- Use of INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING
- Queries tested in PostgreSQL against sample dataset

---

## Viva Video
[video link](https://drive.google.com/drive/folders/1QPqUPHF7JKXvvlUj2cP7yNKg2dMePmgO?usp=sharing)

---

## Conclusion
EventHive shows how a simple booking system can be modelled with three related tables and queried with joins, existence checks, filters and grouped reports.