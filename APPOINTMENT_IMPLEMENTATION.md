# Appointment Booking – Complete Implementation Guide

## Architecture Overview

```
UI (BookAppointmentPage)
  └── reads AppointmentCubit  (flutter_bloc Cubit)
         ├── ServiceApi        (HTTP via ApiClient.getAt → baseurl2)
         ├── DoctorApi         (HTTP via ApiClient.getAt → baseurl2)
         ├── SlotApi           (HTTP via ApiClient.getAt → baseurl2)
         └── AppointmentApi    (HTTP via ApiClient.postAt → baseurl2)

Auth guard lives at the NAVIGATION ENTRY POINT — not inside the page.
Services are displayed grouped by concern/category with a filter chip bar.
```

All four appointment APIs use **`baseurl2`** (`https://demo.youv.ai/api`).

---

## Files Changed or Created

### Modified (7 files)

| File | What Changed |
|------|-------------|
| [lib/core/constants/api_constants.dart](lib/core/constants/api_constants.dart) | Added `astheticBaseUrl`, `staffRolewise`, `availableSlots`, `createAppointment` |
| [lib/core/network/api_client.dart](lib/core/network/api_client.dart) | Added `getAt(baseUrl, path)` + `postAt(baseUrl, path)` for non-default base URLs |
| [lib/features/auth/presentation/bloc/auth_cubit.dart](lib/features/auth/presentation/bloc/auth_cubit.dart) | Added `patientId` + `docexaUserMapId` to `AuthState`; persisted in SharedPreferences; extracted from login `contact` object |
| [lib/features/appoinments/model/service_model.dart](lib/features/appoinments/model/service_model.dart) | Added `category` field; `fromJson` tries `category → concern → service_type → service_category → type` |
| [lib/features/appoinments/model/services/service_api.dart](lib/features/appoinments/model/services/service_api.dart) | Fixed wrong import; switched to `getAt(baseurl2, ...)`; added `/{docexaUserMapId}/{patientId}` to URL |
| [lib/features/dashboard/presentation/pages/book_appointment_page.dart](lib/features/dashboard/presentation/pages/book_appointment_page.dart) | Full rewrite: live API data; concern filter chips; grouped service list; auth check removed from page |
| [lib/app.dart](lib/app.dart) | `AppointmentCubit` registered in `MultiBlocProvider` |

### Modified – Navigation entry points (2 files)

| File | What Changed |
|------|-------------|
| [lib/features/dashboard/presentation/pages/dashboard_page.dart](lib/features/dashboard/presentation/pages/dashboard_page.dart) | All 3 `BookAppointmentPage` navigations call `ensureAuthenticated` before pushing |
| [lib/features/dashboard/presentation/pages/services_page.dart](lib/features/dashboard/presentation/pages/services_page.dart) | Both `BookAppointmentPage` navigations call `ensureAuthenticated` before pushing |

### Modified – API base URL (2 files)

| File | Before | After |
|------|--------|-------|
| [lib/features/appoinments/model/services/doctor_api.dart](lib/features/appoinments/model/services/doctor_api.dart) | `getAt(astheticBaseUrl, ...)` | `getAt(baseurl2, ...)` |
| [lib/features/appoinments/model/services/slot_api.dart](lib/features/appoinments/model/services/slot_api.dart) | `getAt(astheticBaseUrl, ...)` | `getAt(baseurl2, ...)` |

### Created (7 files)

| File | Purpose |
|------|---------|
| [lib/features/appoinments/model/doctor_model.dart](lib/features/appoinments/model/doctor_model.dart) | Doctor/therapist model; `isDoctor` / `isTherapist` role-aware getters |
| [lib/features/appoinments/model/slot_model.dart](lib/features/appoinments/model/slot_model.dart) | `SlotStatus` enum (available / booked / occupied); null-safe JSON parsing |
| [lib/features/appoinments/model/room_model.dart](lib/features/appoinments/model/room_model.dart) | Room model + placeholder list (TODO: replace with real API) |
| [lib/features/appoinments/model/services/doctor_api.dart](lib/features/appoinments/model/services/doctor_api.dart) | `GET baseurl2/api/v3/…/staff/rolewise` |
| [lib/features/appoinments/model/services/slot_api.dart](lib/features/appoinments/model/services/slot_api.dart) | `GET baseurl2/api/v3/getAvaliableSlotsByRooms/…`; filters past slots without `intl` |
| [lib/features/appoinments/model/services/appointment_api.dart](lib/features/appoinments/model/services/appointment_api.dart) | `POST baseurl2/appointment/createnew` |
| [lib/features/appoinments/presentation/cubit/appointment_cubit.dart](lib/features/appoinments/presentation/cubit/appointment_cubit.dart) | Full booking state machine (`AppointmentCubit` + `AppointmentState`) |

---

## Authentication Flow

### Rule: auth check lives at the entry point, never inside the page.

```
User taps "Book Appointment" / "Book Now"
          │
          ▼
  ensureAuthenticated(context)        ← in dashboard_page.dart / services_page.dart
          │
    ┌─────┴──────┐
    │            │
  Logged in    Not logged in
    │            │
    │            ▼
    │       LoginPage.show(context)
    │            │
    │       ┌────┴────┐
    │       │         │
    │     Yes         No (cancelled) ──→ nothing happens
    │
    ▼
Navigator.push → BookAppointmentPage
          │
          ▼
  _bootstrap() runs immediately
  (auth always valid here)
          │
          ├── loadServices(patientId, docexaUserMapId)
          ├── loadDoctors(docexaUserMapId)
          └── loadRooms()
```

### Entry points that guard navigation (5 total)

| File | Trigger |
|------|---------|
| `dashboard_page.dart` | Hero "Book Now" button |
| `dashboard_page.dart` | Services showcase treatment card |
| `dashboard_page.dart` | Before/After "Book Appointment" CTA |
| `services_page.dart` | Per-service card "Book" button |
| `services_page.dart` | Floating Action Button |

---

## Booking Flow (Step by Step)

```
BookAppointmentPage opens (user is authenticated)
          │
          ▼
1. Select Consultation Type (Service)
   │  Filter chips: All | Skin Care | Hair | Body | …
   │  Grouped view (all) or filtered view (single concern)
   │  ← ServiceApi: GET baseurl2/servicesPackages/{docexaUserMapId}/{patientId}
          ▼
2. Select Doctor / Therapist
   │  ← DoctorApi: GET baseurl2/api/v3/establishments/users/{id}/staff/rolewise
          ▼
3. Select Room  (placeholder — TODO: real API)
          ▼
4. Pick a Date
   │  ← auto-triggers SlotApi when doctor + room are already selected
          ▼
5. Select Time Slot
   │  ← SlotApi: GET baseurl2/api/v3/getAvaliableSlotsByRooms/{estId}/{doctorId}/{roomId}/{date}
          ▼
6. Confirm Appointment button enabled  (state.canBook == true)
          ▼
7. Tap "Confirm Appointment"
   │  ← AppointmentApi: POST baseurl2/appointment/createnew
          ▼
8. Success SnackBar → Navigator.pop()
         OR
   Error SnackBar (red) → stays on page
```

---

## Services – Concern-Based Grouping

### ServiceModel.category

`ServiceModel` now carries a `category` field. `fromJson` tries these API response
keys in order, taking the first non-empty value:

```
category → concern → service_type → service_category → type → ""
```

### UI behaviour

| Condition | What the user sees |
|-----------|-------------------|
| API returns no category on any service | Flat list, no chips (zero regression) |
| API returns categories | Horizontal chip bar: **All** + one chip per unique concern |
| Chip = **All** (default) | Services grouped under bold sub-headers per concern |
| Chip = specific concern | Only that concern's cards shown (no sub-header needed) |

### Widget tree for the services section

```
_ServicesSection  (StatefulWidget — local _selectedCategory string)
  ├── horizontal ListView of _ConcernChip widgets
  ├── _GroupedServiceList          ← when "All" selected
  │     └── per concern:
  │           _ConcernHeader       ← "── Skin Care ──" style label
  │           _FlatServiceList
  │                 └── _ServiceCard  (name, description, price, duration)
  └── _FlatServiceList             ← when a specific concern is selected
        └── _ServiceCard
```

`_selectedCategory` is **local StatefulWidget state** — nothing in
`AppointmentCubit` or `AppointmentState` changes. The selected *service* is
still tracked in `AppointmentState.selectedService` as before.

### _ServiceCard — what's displayed

| Field | Source | Shown |
|-------|--------|-------|
| Initial letter avatar | `service.name[0]` | Always |
| Name | `service.name` | Always |
| Description | `service.description` | If not empty (1 line, ellipsis) |
| Price | `service.price` (from `base_price`) | If not `"0"` or empty — `₹{price}` |
| Duration | `service.duration` (from `est_duration_min`) | If `> 0` — `{n} min` |

---

## API Contracts

### Base URLs (all appointment calls)

```dart
// lib/core/constants/api_constants.dart
static const String baseurl2 = 'https://demo.youv.ai/api';   // ← all 4 APIs use this
```

### 1 · Services & Packages
```http
GET https://demo.youv.ai/api/servicesPackages/{docexaUserMapId}/{patientId}
Authorization: Bearer {token}

Response:
{
  "success": true,
  "data": {
    "services": [
      {
        "id": 5,
        "name": "HydraFacial",
        "description": "Deep cleansing treatment",
        "base_price": "3499",
        "est_duration_min": 40,
        "category": "Skin Care"      ← or concern / service_type / etc.
      }
    ]
  }
}
```

### 2 · Staff (Doctors & Therapists)
```http
GET https://demo.youv.ai/api/api/v3/establishments/users/{docexaUserMapId}/staff/rolewise
Authorization: Bearer {token}

Response (handles both shapes):
{ "data": [...] }
{ "data": { "doctors": [...], "therapists": [...] } }
```

### 3 · Available Slots
```http
GET https://demo.youv.ai/api/api/v3/getAvaliableSlotsByRooms/{estId}/{doctorId}/{roomId}/yyyy-MM-dd
Authorization: Bearer {token}

Response:
{
  "data": [
    { "time": "09:00 AM", "is_booked": false },
    { "time": "09:30 AM", "is_booked": true  }
  ]
}
```
Past slots on today's date are filtered out by `SlotApi._parseSlotTime`.

### 4 · Create Appointment
```http
POST https://demo.youv.ai/api/appointment/createnew
Authorization: Bearer {token}
Content-Type: application/json

{
  "patient_id":         "278",
  "docexa_user_map_id": 70690,
  "service_id":         5,
  "doctor_id":          12,
  "room_id":            1,
  "slot_time":          "10:00 AM",
  "appointment_date":   "2026-06-01"
}
```

---

## Auth Data – What Was Added

### Login Response Used
```json
{
  "token": "...",
  "contact": {
    "patient_id": "278",
    "docexa_user_map_id": 70690
  }
}
```

### New SharedPreferences Keys

| Key | Type | When Written |
|-----|------|-------------|
| `auth_patient_id` | String | `loginWithEmail`, `loginWithPhone`, `register` |
| `auth_docexa_user_map_id` | int | same |

Both are cleared on `logout()` and restored on app start via `_loadUser()`.

### New AuthState Fields

```dart
final String patientId;      // "278"
final int docexaUserMapId;   // 70690
```

---

## AppointmentCubit – State Machine

```
AppointmentCubit
  │
  ├── loadServices(patientId, docexaUserMapId)
  │     emits: loadingServices=true → services=[...], loadingServices=false
  │
  ├── selectService(service)
  │     clears: doctors, selectedDoctor, slots, selectedSlot
  │
  ├── loadDoctors(docexaUserMapId)
  │     emits: loadingDoctors=true → doctors=[...], loadingDoctors=false
  │
  ├── selectDoctor(doctor)
  │     clears: slots, selectedSlot
  │
  ├── loadRooms()
  │     emits: rooms=[placeholder list]   (synchronous)
  │
  ├── selectRoom(room)
  │     clears: slots, selectedSlot
  │     auto-triggers: loadSlots() if doctor already selected
  │
  ├── selectDate(date)
  │     clears: slots, selectedSlot
  │     auto-triggers: loadSlots() if doctor + room already selected
  │
  ├── selectSlot(slot)
  │     emits: selectedSlot=slot
  │
  └── bookAppointment(patientId, docexaUserMapId)
        emits: booking=true
        → success: booking=false, booked=true
        → failure: booking=false, errorMessage="..."
```

### `canBook` getter
```dart
bool get canBook =>
    selectedService != null &&
    selectedDoctor  != null &&
    selectedSlot    != null &&
    selectedRoom    != null;
```

---

## `copyWith` Null-Clearing Pattern

Dart's `??` operator means passing `field: null` in `copyWith` silently falls
back to the existing value. `AppointmentState.copyWith` uses boolean clear flags:

```dart
// WRONG — selectedDoctor keeps its old value:
state.copyWith(selectedDoctor: null)

// CORRECT — selectedDoctor is set to null:
state.copyWith(clearSelectedDoctor: true)
```

Flags available: `clearSelectedService`, `clearSelectedDoctor`,
`clearSelectedSlot`, `clearSelectedRoom`, `clearError`.

---

## Slot Visual States

| State | Appearance | Selectable |
|-------|-----------|-----------|
| Available | White background, maroon border on select | Yes |
| Selected | Maroon fill, white text | Yes |
| Booked | Mauve background, "Booked" label, 50% opacity | No |
| Occupied | Pink tint, "Occupied" label, 50% opacity | No |
| Past today | Filtered out entirely by `SlotApi` | — |

---

## Error Handling Matrix

| Scenario | Where Caught | User Sees |
|----------|-------------|----------|
| No internet / timeout | `catch(e)` in each `load*` | "Could not load …" + Retry |
| Empty services | `state.services.isEmpty` | Empty card + Retry |
| Empty doctors | `state.doctors.isEmpty` | Empty card + Retry |
| Empty slots | `state.slots.isEmpty` | Empty card + Retry |
| Booking API error | `AppointmentApi` returns error string | Red SnackBar |
| Not logged in | `ensureAuthenticated` at nav entry | Login modal; page never opens |
| Session expired mid-session | Server error on POST | Red SnackBar with server message |

---

## Room Selection (Placeholder)

Three placeholder rooms (`Room 1`, `Room 2`, `Room 3`) are served by
`RoomModel.placeholders()`. When the real rooms API is ready:

1. Create `lib/features/appoinments/model/services/room_api.dart`
2. Call it from `AppointmentCubit.loadRooms()`
3. Remove `RoomModel.placeholders()`

---

## Configuration

All appointment-related API calls use `baseurl2`. Update it in
[lib/core/constants/api_constants.dart](lib/core/constants/api_constants.dart):

```dart
static const String baseurl2 = 'https://demo.youv.ai/api';  // ← change this
```

`astheticBaseUrl` remains in the constants file but is no longer used by the
appointment module (kept for potential future use).

---

## Key Concepts Used

### Cubit (flutter_bloc)
A simplified BLoC that emits states directly without events. Used here because
the booking flow is a linear step-through — no event queuing needed.

### BlocConsumer
Combines `BlocBuilder` (rebuild UI) and `BlocListener` (side-effects: SnackBars,
`Navigator.pop`) in one widget. `listenWhen` ensures SnackBars only fire on
actual changes.

### StatefulWidget for local UI state
`_ServicesSection` is a `StatefulWidget` that owns `_selectedCategory` — a
purely presentational filter. It does not belong in `AppointmentCubit` because
it has no effect on the booking flow; it only changes which cards are visible.
This keeps the cubit lean and focused on domain logic.

### Cascade auto-loading
`selectRoom` and `selectDate` automatically call `loadSlots` when both a doctor
and room are already selected. This saves the user an extra tap.

### Immutable state with copyWith
`AppointmentState` is `Equatable` and always replaced, never mutated. The
`copyWith` method creates a new instance with only changed fields updated.

### Guards at the boundary
Authentication is enforced at the navigation boundary
(`ensureAuthenticated` before `Navigator.push`), not inside the widget. The
page can safely assume the user is logged in and `patientId` / `docexaUserMapId`
are available in `AuthCubit.state`.

### Graceful fallback for missing data
- No category on services → chips hidden, flat list shown (zero regression)
- Empty `description`, `price`, or `duration` → those fields simply not rendered
- Unknown slot status → treated as available (safe default)
- Unknown doctor role → shown without doctor/therapist label
