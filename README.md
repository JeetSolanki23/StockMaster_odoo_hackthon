# **StockMaster – Inventory Management System (IMS)**

*A complete, modular, real-time inventory management platform built for modern warehouse operations.*

---

## ⭐ **Hackathon Project Overview**

StockMaster is a **full-featured Inventory Management System** designed to eliminate manual paperwork, Excel tracking, and inconsistent stock records.
It provides a **centralized, accurate, and real-time** view of everything happening inside a warehouse.

This system was created for a hackathon to demonstrate:

* High-quality engineering
* Clean architecture
* Real-world business utility
* Modern UI/UX
* Strong focus on maintainability and scalability

---

## 🎥 **Demo Video**

*A full walkthrough demonstrating the system in action.*

📌 **Demo Video Link:**
👉 *(insert your video link here)*
(I left it blank so you can paste it yourself)

---

# 🎯 **Problem Statement**

Warehouses and small/medium businesses often struggle with:

* Manual registers
* Scattered Excel sheets
* Lack of real-time stock visibility
* Errors during receiving / dispatching
* No traceability of who moved what and when
* Missing low-stock alerts

These issues lead to:

* Lost stock
* Delayed shipments
* Operational bottlenecks
* No audit history

---

# 💡 **Solution — StockMaster**

StockMaster provides a **centralized, digital inventory management system** with:

* Real-time stock tracking
* Multi-warehouse, multi-location support
* Complete stock movement history
* Role-based workflows
* Automated adjustments & ledger logging
* Clean and fast UI
* Backend powered by secure Supabase services

---

# 🏗 **System Architecture**

Based entirely on the uploaded system design document:
📄 `/mnt/data/StockMaster.pdf`

### **Core Modules**

* Authentication + OTP reset
* Dashboard KPIs
* Product Management
* Receipts (Incoming Goods)
* Deliveries (Outgoing Goods)
* Internal Transfers
* Stock Adjustments
* Move History / Ledger
* Warehouse & Location Settings
* Profile Module

### **Tech Stack**

* **React + Vite** – Fast, modern UI
* **TypeScript** – Type safety
* **TailwindCSS + shadcn/ui** – Clean, elegant components
* **Supabase** – Database + Auth + API
* **Node.js Runtime**

---

# 🚀 **Features**

## **📊 Dashboard**

Real-time visibility into:

* Total products
* Low / out-of-stock items
* Pending receipts
* Pending deliveries
* Scheduled transfers

With filters for:

* Document type
* Status (Draft → Done)
* Warehouse
* Category

---

## **📦 Product Management**

* Create & update products
* SKU / Code / Category / UoM
* Initial stock option
* Reordering rules
* Stock per location view

---

## **📥 Receipts — Incoming Stock**

* Add supplier
* Add products
* Validate → stock increases
* Logged in Stock Ledger

---

## **📤 Delivery Orders — Outgoing Stock**

* Pick
* Pack
* Validate → stock decreases
* Ledger entry created

---

## **🔄 Internal Transfers**

* Move between warehouses, racks, bins
* Total stock unchanged
* Location updated
* Fully logged

---

## **⚖ Inventory Adjustments**

* Select product + location
* Enter counted quantity
* Auto-updates system stock
* Perfect for audits & damage corrections

---

## **📚 Stock Move History**

Each move logs:

* Product
* From location → To location
* Quantity
* Timestamp
* User
* Linked document (receipt/delivery/adjustment)

---

# 🔐 **Security**

Your GitHub repo does NOT expose any secrets.

Protected files:

* `.env`
* `supabase/config.toml`

Included for reference (safe):

* `.env.example`
* `supabase/config.example.toml`

Secrets must be added manually before running.

---

# 📦 **Installation**

### **1. Clone repo**

```sh
git clone <YOUR_REPO_URL>
cd stockmaster
```

### **2. Install dependencies**

```sh
npm install
```

---

# 🔧 **Environment Setup**

### **.env file**

```sh
cp .env.example .env
```

Fill with:

```
SUPABASE_URL=
SUPABASE_ANON_KEY=
JWT_SECRET=
```

### **Supabase config**

```sh
cp supabase/config.example.toml supabase/config.toml
```

Insert your:

* anon key
* service role key
* project URL

---

# ▶️ **Run the Project**

```sh
npm run dev
```

URL:

```
http://localhost:5173
```

---

# 🧪 **How Judges Can Test the System**

### **1. Create a product**

* Add name, SKU, category
* Verify it appears in product list

### **2. Receive stock**

* Create a receipt
* Add product & quantity
* Validate
* Check stock increases

### **3. Deliver goods**

* Create delivery
* Validate
* Stock should decrease

### **4. Perform internal transfer**

* Move stock between locations
* Total stock remains same
* Location updates

### **5. Try an inventory adjustment**

* Change stock via count
* Ledger updates correctly

### **6. Review dashboard**

* KPIs update accurately
* Low-stock alerts visible

### **7. Test OTP reset**

* Request OTP
* Reset password

---

# 🧱 **Folder Structure**

```
src/
  components/
  pages/
  lib/
  hooks/
  services/
supabase/
  migrations/
  config.toml (ignored)
.env (ignored)
```

---

# 💻 **Future Enhancements**

* Admin roles
* Barcode scanning
* Multi-currency support
* Mobile app version
* Purchase order integration
