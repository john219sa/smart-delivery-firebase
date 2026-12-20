# Waslet - Database Design

Stack: PostgreSQL + Prisma ORM

## Enums
- Role: CUSTOMER, RESTAURANT, DRIVER, ADMIN
- ApprovalStatus: PENDING, APPROVED, REJECTED
- OrderStatus: PENDING, ACCEPTED, PREPARING, READY, PICKED_UP, ON_THE_WAY, DELIVERED, CANCELLED, REJECTED
- PaymentMethod: CASH, CARD, WALLET
- DiscountType: PERCENT, FIXED

## ERD

```mermaid
erDiagram
    USERS ||--o{ ADDRESSES : has
    USERS ||--o| DRIVER_PROFILES : "driver details"
    USERS ||--o{ RESTAURANTS : owns
    USERS ||--o| WALLETS : owns
    USERS ||--o{ NOTIFICATIONS : receives
    USERS ||--o{ SUPPORT_TICKETS : opens
    USERS ||--o{ FAVORITES : saves
    CATEGORIES ||--o{ RESTAURANTS : classifies
    RESTAURANTS ||--o{ WORKING_HOURS : has
    RESTAURANTS ||--o{ MENU_SECTIONS : has
    RESTAURANTS ||--o{ COUPONS : offers
    RESTAURANTS ||--o{ FAVORITES : "saved in"
    MENU_SECTIONS ||--o{ MENU_ITEMS : contains
    MENU_ITEMS ||--o{ ITEM_EXTRAS : offers
    USERS ||--o{ ORDERS : "places as customer"
    USERS ||--o{ ORDERS : "delivers as driver"
    RESTAURANTS ||--o{ ORDERS : receives
    ADDRESSES ||--o{ ORDERS : "delivered to"
    COUPONS ||--o{ ORDERS : "applied to"
    ORDERS ||--|{ ORDER_ITEMS : contains
    MENU_ITEMS ||--o{ ORDER_ITEMS : "ordered as"
    ORDER_ITEMS ||--o{ ORDER_ITEM_EXTRAS : has
    ITEM_EXTRAS ||--o{ ORDER_ITEM_EXTRAS : "chosen as"
    ORDERS ||--o{ ORDER_STATUS_HISTORY : logs
    ORDERS ||--o| REVIEWS : has
    ORDERS ||--o{ MESSAGES : has
    WALLETS ||--o{ WALLET_TRANSACTIONS : records

    USERS {
        uuid id PK
        string role
        string full_name
        string email
        string phone
        string password_hash
        string avatar_url
        string language
        string referral_code
        uuid referred_by FK
        boolean is_active
        datetime created_at
    }
    ADDRESSES {
        uuid id PK
        uuid user_id FK
        string label
        string street
        float lat
        float lng
        boolean is_default
    }
    DRIVER_PROFILES {
        uuid id PK
        uuid user_id FK
        string vehicle_type
        string plate_number
        string license_url
        string national_id_url
        string approval_status
        boolean is_online
        float lat
        float lng
        float rating_avg
    }
    CATEGORIES {
        uuid id PK
        string name_ar
        string name_en
        string icon_url
    }
    RESTAURANTS {
        uuid id PK
        uuid owner_id FK
        uuid category_id FK
        string name
        string description
        string logo_url
        string cover_url
        string approval_status
        boolean is_open
        float rating_avg
        float lat
        float lng
        decimal delivery_fee
    }
    WORKING_HOURS {
        uuid id PK
        uuid restaurant_id FK
        int day_of_week
        string open_time
        string close_time
    }
    MENU_SECTIONS {
        uuid id PK
        uuid restaurant_id FK
        string name
        int sort_order
    }
    MENU_ITEMS {
        uuid id PK
        uuid section_id FK
        uuid restaurant_id FK
        string name
        string description
        decimal price
        string image_url
        boolean is_available
    }
    ITEM_EXTRAS {
        uuid id PK
        uuid menu_item_id FK
        string name
        decimal price
    }
    ORDERS {
        uuid id PK
        uuid customer_id FK
        uuid restaurant_id FK
        uuid driver_id FK
        uuid address_id FK
        uuid coupon_id FK
        string status
        string payment_method
        decimal subtotal
        decimal delivery_fee
        decimal discount
        decimal total
        string notes
        datetime scheduled_at
        datetime created_at
    }
    ORDER_ITEMS {
        uuid id PK
        uuid order_id FK
        uuid menu_item_id FK
        int quantity
        decimal unit_price
    }
    ORDER_ITEM_EXTRAS {
        uuid id PK
        uuid order_item_id FK
        uuid extra_id FK
        decimal price
    }
    ORDER_STATUS_HISTORY {
        uuid id PK
        uuid order_id FK
        string status
        datetime changed_at
    }
    REVIEWS {
        uuid id PK
        uuid order_id FK
        int restaurant_rating
        int driver_rating
        string comment
        datetime created_at
    }
    FAVORITES {
        uuid id PK
        uuid user_id FK
        uuid restaurant_id FK
    }
    COUPONS {
        uuid id PK
        uuid restaurant_id FK
        string code
        string discount_type
        decimal discount_value
        decimal min_order
        datetime expires_at
        boolean is_active
    }
    WALLETS {
        uuid id PK
        uuid user_id FK
        decimal balance
        int loyalty_points
    }
    WALLET_TRANSACTIONS {
        uuid id PK
        uuid wallet_id FK
        string type
        decimal amount
        datetime created_at
    }
    NOTIFICATIONS {
        uuid id PK
        uuid user_id FK
        string title
        string body
        boolean is_read
        datetime created_at
    }
    MESSAGES {
        uuid id PK
        uuid order_id FK
        uuid sender_id FK
        string body
        datetime sent_at
    }
    SUPPORT_TICKETS {
        uuid id PK
        uuid user_id FK
        string subject
        string message
        string status
        datetime created_at
    }
    BANNERS {
        uuid id PK
        string title
        string image_url
        boolean is_active
    }
```

## Design Notes
- One users table with a role column. Drivers have extra data in driver_profiles.
- Restaurants and drivers start as PENDING and need admin approval.
- order_items.unit_price stores the price at order time, so later menu price changes do not affect old orders.
- order_status_history powers live tracking and reports.
- reviews are linked to the order, so restaurant and driver ratings come from one completed order.