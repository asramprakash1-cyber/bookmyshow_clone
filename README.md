# CinePass — Premium BookMyShow Clone & Ticket Booking Portal

CinePass is a visually stunning, premium single-page **Ticket Booking Web Application (BookMyShow Clone)** built using a modern dark cinematic theme, glassmorphism aesthetics, vibrant neon styling, and fluid interactive elements. 

The application is fully integrated with a local **PostgreSQL database** to persist booking records and features a direct **n8n Webhook Integration** to send email confirmations automatically upon checkout using custom SMTP configurations.

---

## 🎬 Key Features

1. **Stunning Dark Cinematic Interface**:
   - Built with deep dark blues, glowing neon accents, glassmorphic card overlays, and subtle backdrop radial gradient spots.
   - Smooth modern animations for movie hover previews, select-states, and modal scale-ups.
2. **Interactive Movie Explorer**:
   - Browse high-definition movie banners and detail cards.
   - Real-time searching and filtering by genres (Action, Sci-Fi, Drama, Thriller).
   - Cinematic details overlay detailing duration, dimension (3D IMAX, 2D), casting list, ratings, and comprehensive synopsis.
3. **Interactive Showtime & Theater Picker**:
   - Easily switch theatres (IMAX, Luxury Recliners, Standard) and showtimes with instant recalculation of rates.
4. **Interactive Seating Grid Layout**:
   - An elegant seating grid mapping premium, executive, and standard seat selections.
   - Real-time seat state tracking (Available, Selected, Reserved/Sold).
   - Multi-seat limit selection (up to 6 seats per transaction).
5. **Dynamic Receipt & Billing Console**:
   - Automatic live checkout slip calculating ticket quantities, subtotals, convenience fees (5%), and total payable amount.
6. **Robust Booking History Dashboard**:
   - A dedicated history dashboard displaying real-time statistics (total tickets booked, total wallet spend, loyalty status).
   - Rich datatable logging reference IDs, showtimes, seats, and booked date.
7. **n8n & SMTP Automation**:
   - Setup modal to link any active n8n Webhook URL.
   - Automatic execution of webhook triggers upon successful ticket booking.

---

## 🛠️ Architecture & Tech Stack

- **Frontend**: Vanilla HTML5, CSS3 Custom Properties (Variables), modern HSL tailoring, glassmorphic backdrops, FontAwesome 6, and Vanilla ES6 JavaScript.
- **Backend**: Node.js, Express.js (REST API endpoints).
- **Database**: PostgreSQL (persisted state storing full details, references, and seat arrays).
- **Automation**: n8n Webhook triggers with Gmail SMTP relay service for dispatching HTML invoice confirmations.

---

## 🚀 Setup & Launch Instructions

### 1. Database Configuration
Ensure a PostgreSQL server is running and a database named `PLA` is created. Set up the schema by executing the following query:

```sql
CREATE TABLE IF NOT EXISTS public.ticket_bookings (
    id SERIAL PRIMARY KEY,
    booking_ref VARCHAR(20) UNIQUE NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    customer_email VARCHAR(100) NOT NULL,
    customer_phone VARCHAR(20) NOT NULL,
    movie_title VARCHAR(150) NOT NULL,
    theater VARCHAR(100) NOT NULL,
    showtime VARCHAR(50) NOT NULL,
    seats TEXT[] NOT NULL,
    ticket_count INTEGER NOT NULL,
    total_price NUMERIC(10, 2) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);
```

### 2. Install Dependencies & Start Server
Run the following commands in your workspace:

```bash
# Install dependencies
npm install

# Start the Node.js Express server
node server.js
```

The application will be live at: **[http://localhost:3000](http://localhost:3000)**

### 3. Setup n8n Email Ticket Workflow
1. Start your local n8n instance on **[http://localhost:5678](http://localhost:5678)**.
2. Create a new n8n workflow with a **Webhook Trigger** (Method: `POST`, Path: `send-ticket`).
3. Connect the Webhook to an **Email Send (SMTP)** node using the configured `Gmail SMTP` credentials.
4. Copy the Webhook **Test URL** from n8n.
5. In CinePass (at http://localhost:3000), click the **n8n Webhook Inactive** button in the header, paste your copied URL, and click **Save**.
6. Book a ticket to automatically trigger n8n to send your cinematic receipt directly to your inbox!
