-- EventHive Booking System | queries.sql
-- Database: PostgreSQL
-- Tables used : users, events, bookings
-- Query 1: Booking History
-- Return the booking ID, attendee’s name, event ID, event title, ticket quantity, original booking total, and status for every booking. Include cancelled bookings and order by booking ID from lowest to highest.
-- Required columns: booking_id, attendee_name, event_id, event_title, tickets_booked, total_price, status
-- Use INNER JOIN across all three tables.
SELECT
  b.id AS booking_id,
  u.name AS attendee_name,
  e.id AS event_id,
  e.title AS event_title,
  b.tickets_booked AS tickets_booked,
  b.total_price AS total_price,
  b.status AS status
FROM
  bookings AS b
  INNER JOIN events AS e ON e.id = b.event_id
  INNER JOIN users AS u ON u.id = b.attendee_id
ORDER BY
  b.id ASC;


-- Query 2: Events with no booking history
-- Find events that have never received a booking. An event with only cancelled bookings still has booking history. Return the event ID, title, and category in ascending event ID order.
-- Required columns: event_id, title, category
-- User NOT EXISTS.
SELECT
  e.id event_id,
  e.title title,
  e.category category
FROM
  events e
WHERE
  NOT EXISTS (
    SELECT
      1
    FROM
      bookings b
    WHERE
      b.event_id = e.id
  )
ORDER BY
  event_id ASC;


-- Query 3: Available tech events
-- Find events in the tech category that have at least one available seat and start on or after 1 February 2027 at 09:00 in Dhaka (2027-02-01 09:00:00+06). Use this fixed cutoff even if you run the query on another day. Return the event ID, title, available seats, and price. Sort by start time, then event ID, both ascending.
-- Required columns: event_id, title, available_seats, price
-- Use WHERE, AND, and ORDER BY.
SELECT
  id event_id,
  title,
  available_seats,
  price
FROM
  events
WHERE
  category = 'tech'
  AND available_seats > 0
  AND date >= timestamptz '2027-02-01 09:00:00+06'
ORDER BY
  date ASC,
  event_id ASC;


-- Query 4: Ticket sales and revenue 
-- Report only events with more than two confirmed bookings. For each qualifying event, show its ID, title, number of confirmed bookings, total tickets sold, and revenue from confirmed bookings. Keep events with the same title separate. Show the highest revenue first. If two events have the same revenue, show the smaller event ID first.
-- Required columns: event_id, title, confirmed_bookings, tickets_sold, revenue
-- Use WHERE, GROUP BY, HAVING, COUNT, and SUM.
SELECT
  e.id event_id,
  e.title title,
  count(*) confirmed_bookings,
  sum(b.tickets_booked) tickets_sold,
  sum(b.total_price) revenue
FROM
  events e
  JOIN bookings b ON b.event_id = e.id
WHERE
  b.status = 'confirmed'
GROUP BY
  e.id
HAVING
  count(*) > 2
ORDER BY
  revenue DESC,
  event_id ASC;