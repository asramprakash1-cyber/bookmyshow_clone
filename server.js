const express = require('express');
const { Pool } = require('pg');
const path = require('path');

const app = express();
const port = 3000;

app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

// PostgreSQL connection pool (Connecting to the PLA database)
const pool = new Pool({
  host: 'localhost',
  port: 5432,
  database: 'PLA',
  user: 'postgres',
  password: '12345'
});

// Test database connection on startup
pool.query('SELECT NOW()', (err, res) => {
  if (err) {
    console.error('❌ Database connection failed:', err.message);
  } else {
    console.log('✅ Connected to PostgreSQL (PLA database) successfully.');
  }
});

// Helper function to generate unique booking reference
function generateBookingRef() {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  let ref = 'BMS-';
  for (let i = 0; i < 6; i++) {
    ref += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return ref;
}

// API endpoint to book tickets
app.post('/api/book', async (req, res) => {
  const { customerName, customerEmail, customerPhone, movieTitle, theater, showtime, seats, totalPrice } = req.body;

  // Basic validation
  if (!customerName || !customerEmail || !customerPhone || !movieTitle || !theater || !showtime || !seats || !seats.length || !totalPrice) {
    return res.status(400).json({ error: 'All fields are required and at least one seat must be selected.' });
  }

  const bookingRef = generateBookingRef();
  const ticketCount = seats.length;

  try {
    const insertQuery = `
      INSERT INTO public.ticket_bookings (
        booking_ref, customer_name, customer_email, customer_phone, movie_title, theater, showtime, seats, ticket_count, total_price
      ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
      RETURNING *;
    `;

    const result = await pool.query(insertQuery, [
      bookingRef,
      customerName,
      customerEmail,
      customerPhone,
      movieTitle,
      theater,
      showtime,
      seats,
      ticketCount,
      totalPrice
    ]);

    console.log(`🎟️ Ticket booked successfully! Ref: ${bookingRef}`);
    res.status(201).json(result.rows[0]);
  } catch (err) {
    console.error('❌ Error saving booking:', err.message);
    res.status(500).json({ error: 'Failed to save booking in database: ' + err.message });
  }
});

// API endpoint to fetch all bookings (history dashboard)
app.get('/api/bookings', async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM public.ticket_bookings ORDER BY created_at DESC;');
    res.json(result.rows);
  } catch (err) {
    console.error('❌ Error fetching bookings:', err.message);
    res.status(500).json({ error: 'Failed to fetch bookings: ' + err.message });
  }
});

// Serve the index.html page for all other requests
app.get('*', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

app.listen(port, () => {
  console.log(`\x1b[35m==================================================\x1b[0m`);
  console.log(`\x1b[35m🎬 BOOKMYSHOW TICKET BOOKING LIVE AT http://localhost:${port}\x1b[0m`);
  console.log(`\x1b[35m==================================================\x1b[0m`);
});
