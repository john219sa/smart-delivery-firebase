# Waslet - API Design

Base URL: /api/v1
Format: JSON | Auth: Bearer JWT (access token + refresh token)

## Conventions
- Success response: { "success": true, "data": {...}, "message": "..." }
- Error response: { "success": false, "message": "...", "code": "ERROR_CODE" }
- Pagination: ?page=1&limit=20
- Roles: [Public] [Auth] [Customer] [Restaurant] [Driver] [Admin]

## Auth
- POST /auth/register - create account [Public]
- POST /auth/verify-otp - verify code [Public]
- POST /auth/login [Public]
- POST /auth/refresh - new access token [Public]
- POST /auth/forgot-password [Public]
- POST /auth/reset-password [Public]
- POST /auth/logout [Auth]

## Profile and Addresses
- GET /users/me [Auth]
- PATCH /users/me [Auth]
- PATCH /users/me/password [Auth]
- POST /users/me/avatar [Auth]
- DELETE /users/me - delete account [Auth]
- GET /addresses [Customer]
- POST /addresses [Customer]
- PATCH /addresses/:id [Customer]
- DELETE /addresses/:id [Customer]

## Catalog
- GET /categories [Public]
- GET /banners [Public]
- GET /restaurants - filters: category, search, sort, lat, lng [Public]
- GET /restaurants/:id [Public]
- GET /restaurants/:id/menu [Public]
- GET /menu-items/:id [Public]
- GET /favorites [Customer]
- POST /favorites/:restaurantId [Customer]
- DELETE /favorites/:restaurantId [Customer]

## Orders (Customer)
- POST /coupons/validate [Customer]
- POST /orders - place order [Customer]
- GET /orders - my orders [Customer]
- GET /orders/:id - details and status history [Customer]
- POST /orders/:id/cancel [Customer]
- POST /orders/:id/reorder [Customer]
- POST /orders/:id/review - rate restaurant and driver [Customer]
- GET /orders/:id/messages - chat [Customer, Driver]
- POST /orders/:id/messages [Customer, Driver]

## Wallet and Notifications
- GET /wallet [Customer]
- GET /wallet/transactions [Customer]
- POST /wallet/topup [Customer]
- GET /notifications [Auth]
- PATCH /notifications/:id/read [Auth]
- POST /devices - save push token [Auth]
- POST /support/tickets [Auth]
- GET /support/tickets [Auth]

## Restaurant
- POST /restaurant/apply - join request [Auth]
- GET /restaurant/me [Restaurant]
- PATCH /restaurant/me [Restaurant]
- GET /restaurant/stats [Restaurant]
- GET /restaurant/orders?status= [Restaurant]
- PATCH /restaurant/orders/:id/status - accept, preparing, ready, reject [Restaurant]
- GET /restaurant/menu/sections [Restaurant]
- POST /restaurant/menu/sections [Restaurant]
- PATCH /restaurant/menu/sections/:id [Restaurant]
- DELETE /restaurant/menu/sections/:id [Restaurant]
- POST /restaurant/menu/items [Restaurant]
- PATCH /restaurant/menu/items/:id [Restaurant]
- DELETE /restaurant/menu/items/:id [Restaurant]
- PATCH /restaurant/menu/items/:id/availability [Restaurant]
- PUT /restaurant/working-hours [Restaurant]
- GET /restaurant/coupons [Restaurant]
- POST /restaurant/coupons [Restaurant]
- PATCH /restaurant/coupons/:id [Restaurant]
- GET /restaurant/reviews [Restaurant]
- GET /restaurant/earnings [Restaurant]

## Driver
- POST /driver/apply - join request with documents [Auth]
- GET /driver/me [Driver]
- PATCH /driver/me [Driver]
- PATCH /driver/availability - online/offline [Driver]
- PATCH /driver/location [Driver]
- GET /driver/orders/available [Driver]
- POST /driver/orders/:id/accept [Driver]
- PATCH /driver/orders/:id/status - picked up, on the way, delivered [Driver]
- GET /driver/orders/history [Driver]
- GET /driver/earnings [Driver]
- POST /driver/withdraw [Driver]
- GET /driver/reviews [Driver]

## Admin
- GET /admin/stats [Admin]
- GET /admin/users [Admin]
- PATCH /admin/users/:id/status - activate or suspend [Admin]
- GET /admin/applications - restaurants and drivers [Admin]
- PATCH /admin/applications/:id - approve or reject [Admin]
- GET /admin/orders [Admin]
- CRUD /admin/categories [Admin]
- CRUD /admin/banners [Admin]
- CRUD /admin/coupons [Admin]
- GET /admin/tickets [Admin]
- PATCH /admin/tickets/:id [Admin]
- GET /admin/reports [Admin]

## Real-time Events (Socket.io)
- order:new - to the restaurant when an order is placed
- order:available - to nearby drivers when an order is ready
- order:status-changed - to the customer on every status change
- driver:location-updated - to the customer during delivery
- chat:message - between customer and driver