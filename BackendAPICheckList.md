# SafeOBuddy iOS SDK - Backend API Requirements Checklist

This document outlines all information needed from the backend team before the iOS SDK can be fully integrated and tested.

## API Endpoints Configuration

### 1. Authentication Endpoint

- [ ] **Endpoint Path**: Currently set to `/auth/login` - **CONFIRM ACTUAL PATH**
- [ ] **HTTP Method**: POST (assumed)
- [ ] **Request Format**: JSON
  - [ ] Field names: `username`, `password`, `app_version`, `app_name` - **CONFIRM**
  - [ ] Additional required fields? (e.g., device_id, platform, device_name)
  - [ ] Optional fields?

- [ ] **Response Format**: JSON
  - [ ] Token field name: `token` - **CONFIRM**
  - [ ] User ID field name: `user_id` - **CONFIRM**
  - [ ] Username field name: `username` - **CONFIRM**
  - [ ] Token expiry field: `expires_in` (in seconds) - **CONFIRM IF PRESENT**
  - [ ] Additional fields? (refresh_token, user_type, permissions, etc.)

- [ ] **Error Responses**:
  - [ ] Error response format - **PROVIDE EXAMPLE**
  - [ ] Possible error codes for invalid credentials
  - [ ] Possible error codes for account locked/disabled
  - [ ] Possible error codes for network issues

- [ ] **Authentication**:
  - [ ] Required headers? (X-API-Key, etc.)
  - [ ] Rate limiting policy?
  - [ ] TLS/SSL requirements?

### 2. Get Device List Endpoint

- [ ] **Endpoint Path**: Currently set to `/devices/list` - **CONFIRM ACTUAL PATH**
- [ ] **HTTP Method**: POST or GET? (currently POST)
- [ ] **Authentication**: Bearer token in Authorization header - **CONFIRM**

- [ ] **Request Format**: 
  - [ ] Required fields: `user_id` - **CONFIRM**
  - [ ] Optional filter field: `filter` - **CONFIRM IF SUPPORTED**
  - [ ] Additional filters? (location, status, type, etc.)
  - [ ] Pagination parameters? (page, page_size, limit, offset)
  - [ ] Sorting parameters?

- [ ] **Response Format**:
  - [ ] Devices array field name: `devices` - **CONFIRM**
  - [ ] Count field name: `count` - **CONFIRM**
  - [ ] Total count field name: `total_count` - **CONFIRM**
  - [ ] Pagination fields: `page`, `page_size` - **CONFIRM IF PRESENT**

- [ ] **Device Object Fields**:
  - [ ] `id` - Device unique identifier
  - [ ] `device_code` - Device code for lock records
  - [ ] `name` - Device display name
  - [ ] `status` - Device status (online/offline/error/unknown)
  - [ ] `type` - Device type? (lock, gateway, sensor, etc.)
  - [ ] `location` - Device location?
  - [ ] `is_active` - Active status flag
  - [ ] `firmware_version` - Firmware version?
  - [ ] `battery_level` - Battery percentage?
  - [ ] `last_sync_time` - Last sync timestamp?
  - [ ] Additional fields? (owner_id, created_at, updated_at, etc.)

- [ ] **Error Responses**:
  - [ ] Example error response for unauthenticated user
  - [ ] Example error response for no devices

### 3. Open Lock Endpoint

- [ ] **Endpoint Path**: Currently set to `/lock/open` - **CONFIRM ACTUAL PATH**
- [ ] **HTTP Method**: POST (assumed) - **CONFIRM**
- [ ] **Authentication**: Bearer token - **CONFIRM**

- [ ] **Request Format**:
  - [ ] Required fields: `lock_id`, `user_id` - **CONFIRM**
  - [ ] Optional fields: `reason` - **CONFIRM**
  - [ ] Additional required fields? (device_id, verification_code, etc.)
  - [ ] Enum values for lock_id format?

- [ ] **Response Format**:
  - [ ] `success` - Boolean operation success flag
  - [ ] `lock_id` - Lock identifier
  - [ ] `status` - Lock status after operation (locked/unlocked/jammed/offline)
  - [ ] `timestamp` - Operation timestamp (format?)
  - [ ] `message` - Optional success message
  - [ ] Additional fields? (duration, remaining_battery, etc.)

- [ ] **Error Responses**:
  - [ ] Example error when lock not found
  - [ ] Example error when lock is offline
  - [ ] Example error when lock is jammed
  - [ ] Example error for insufficient permissions

- [ ] **Constraints**:
  - [ ] Rate limiting per lock?
  - [ ] Minimum time between consecutive operations?
  - [ ] Geographic restrictions?

### 4. Close Lock Endpoint

- [ ] **Endpoint Path**: Currently set to `/lock/close` - **CONFIRM ACTUAL PATH**
- [ ] **HTTP Method**: PUT (assumed) - **CONFIRM**
- [ ] **Authentication**: Bearer token - **CONFIRM**

- [ ] **Request Format**:
  - [ ] Required fields: `lock_id`, `user_id` - **CONFIRM**
  - [ ] Optional fields: `reason` - **CONFIRM**
  - [ ] Additional required fields?

- [ ] **Response Format**: (Same as Open Lock)
  - [ ] `success`, `lock_id`, `status`, `timestamp`, `message`
  - [ ] Any additional fields specific to close operation?

- [ ] **Error Responses**: (Same categories as Open Lock)

### 5. Get Lock Records Endpoint

- [ ] **Endpoint Path**: Currently set to `/lock/records` - **CONFIRM ACTUAL PATH**
- [ ] **HTTP Method**: POST (assumed) - **CONFIRM**
- [ ] **Authentication**: Bearer token - **CONFIRM**

- [ ] **Request Format**:
  - [ ] Required fields: `device_code`, `user_id` - **CONFIRM**
  - [ ] Pagination: `limit`, `offset` - **CONFIRM** (or page/page_size)
  - [ ] Date range: `start_date`, `end_date` - **CONFIRM FORMAT (ISO 8601?)**
  - [ ] Additional filters? (action, status, performed_by, etc.)
  - [ ] Default limit if not specified?
  - [ ] Maximum limit allowed?

- [ ] **Response Format**:
  - [ ] Records array field name: `records` - **CONFIRM**
  - [ ] Count field name: `count` - **CONFIRM**
  - [ ] Total count field name: `total_count` - **CONFIRM**
  - [ ] Pagination fields: `page`, `page_size` - **CONFIRM IF PRESENT**

- [ ] **Lock Record Object Fields**:
  - [ ] `id` - Record unique identifier
  - [ ] `device_code` - Device code
  - [ ] `action` - Action performed (open/close/lock/unlock)
  - [ ] `status` - Lock status after action
  - [ ] `timestamp` - Action timestamp (ISO 8601?)
  - [ ] `performed_by` - User who performed action?
  - [ ] `duration` - How long lock remained in that state?
  - [ ] `verification_method` - How lock was verified? (PIN, biometric, card, etc.)
  - [ ] Additional fields? (created_at, updated_at, remote_id, etc.)

- [ ] **Error Responses**:
  - [ ] Example when device not found
  - [ ] Example when no records available
  - [ ] Example when date range is invalid

## Response Format Standards

### Generic Response Wrapper

- [ ] Is there a standard response wrapper for all endpoints?
- [ ] Example response:
  ```json
  {
    "status": "success",
    "data": { /* actual response */ },
    "error": null
  }
  ```
  **OR**
  ```json
  {
    "success": true,
    "data": { /* actual response */ }
  }
  **OR direct response without wrapper?**

### Error Response Format

- [ ] Standard error response structure:
  ```json
  {
    "code": 400,
    "message": "Error message",
    "details": "Additional details"
  }
  ```
  **CONFIRM ACTUAL FORMAT**

## HTTP Standards

### Status Codes

- [ ] Confirm status code usage:
  - [ ] 200 - Success
  - [ ] 201 - Created
  - [ ] 204 - No Content
  - [ ] 400 - Bad Request
  - [ ] 401 - Unauthorized
  - [ ] 403 - Forbidden
  - [ ] 404 - Not Found
  - [ ] 409 - Conflict (duplicate, etc.)
  - [ ] 500 - Server Error
  - [ ] 503 - Service Unavailable
  - [ ] Custom status codes? (If yes, provide mapping)

### Headers

- [ ] Required headers:
  - [ ] Content-Type: application/json - **CONFIRM**
  - [ ] Accept: application/json - **CONFIRM**
  - [ ] User-Agent format - **CONFIRM IF REQUIRED**
  - [ ] X-API-Key or similar? - **CONFIRM**
  - [ ] Additional required headers?

- [ ] Response headers:
  - [ ] Rate limit headers (X-RateLimit-Limit, X-RateLimit-Remaining, X-RateLimit-Reset)?
  - [ ] Caching headers?

### Timeouts and Rate Limiting

- [ ] Request timeout (SDK currently uses 30 seconds) - **CONFIRM IF ACCEPTABLE**
- [ ] Rate limiting:
  - [ ] Requests per minute/hour?
  - [ ] Per endpoint limits?
  - [ ] Per user limits?
  - [ ] Backoff strategy when rate limited?

## Authentication & Security

### Token Management

- [ ] Token format: JWT, opaque string, or other? - **CONFIRM**
- [ ] Token expiry: When does token expire?
- [ ] Token refresh:
  - [ ] Is refresh token supported? - **CONFIRM**
  - [ ] Refresh endpoint: - **PROVIDE IF SUPPORTED**
  - [ ] Refresh mechanism: Bearer token + refresh token?
  - [ ] Refresh token expiry?

### Security

- [ ] TLS/SSL version requirements (TLS 1.2+)?
- [ ] Certificate pinning required?
- [ ] CORS requirements if used from web?
- [ ] OWASP compliance standards?
- [ ] Request signing/HMAC required?

## Data Format Standards

### Date/Time Format

- [ ] ISO 8601 format (e.g., "2024-01-15T14:30:00Z") - **CONFIRM**
- [ ] Timezone handling (UTC assumed)?
- [ ] Date only vs datetime?

### Field Naming Convention

- [ ] snake_case (e.g., `user_id`) - **CONFIRMED IN EXAMPLES**
- [ ] Confirm for all endpoints

### Enum Values

- [ ] Device Status values: online, offline, error, unknown - **CONFIRM EXACT VALUES**
- [ ] Lock Status values: locked, unlocked, jammed, offline, unknown - **CONFIRM EXACT VALUES**
- [ ] Lock Action values: open, close, lock, unlock, unknown - **CONFIRM EXACT VALUES**
- [ ] Additional status/action values?

## Backend Features Not Yet Implemented in SDK

These features should be implemented once backend confirms support:

- [ ] **Token Refresh**: Automatic token refresh when expired
- [ ] **WebSocket Support**: Real-time device status and lock notifications
- [ ] **Biometric Unlock**: Fingerprint/Face ID verification before operations
- [ ] **Multi-factor Authentication**: 2FA support
- [ ] **Device Sharing**: Share devices with other users
- [ ] **Access Control Lists**: Fine-grained permissions per device
- [ ] **Scheduled Locks**: Lock/unlock on a schedule
- [ ] **Notifications**: Push notifications for lock events
- [ ] **Audit Logs**: Detailed access logs and audit trails
- [ ] **Analytics**: Usage statistics and insights

## API Documentation Requirements

From Backend Team, please provide:

- [ ] OpenAPI/Swagger specification
- [ ] Postman collection
- [ ] API documentation (links, examples)
- [ ] Example request/response JSON for each endpoint
- [ ] Error code reference
- [ ] API changelog/version history
- [ ] SLA and uptime commitment

## Testing Requirements

- [ ] Test API endpoints (sandbox/staging)?
  - [ ] Test credentials
  - [ ] Test device codes
  - [ ] Test lock IDs
- [ ] Mock data for testing?
- [ ] Performance/load testing guidelines?

## Deployment & Production

- [ ] Production API base URL
- [ ] Staging API base URL
- [ ] Development API base URL
- [ ] Certificate pinning requirements for production?
- [ ] API version management strategy?
- [ ] Deprecated endpoint sunset schedule?

## Known Issues / Limitations

### Current Placeholders in Code

1. **AuthenticationManager.swift:57** - `TODO: Implement token refresh endpoint once backend confirms the endpoint`
   - Status: Waiting for backend token refresh endpoint specification

2. **LockModels.swift:10** - `TODO: Confirm if additional parameters are required (e.g., verification code, timestamp)`
   - Status: Waiting for requirements clarification

3. **DeviceModels.swift:19** - `TODO: Confirm additional device fields from backend`
   - Status: Waiting for complete device model specification

4. **LockModels.swift:113** - `TODO: Confirm pagination fields from backend`
   - Status: Waiting for pagination implementation details

## Sign-Off Checklist

Once backend team provides all information, check off:

- [ ] All endpoint paths confirmed
- [ ] All request formats confirmed
- [ ] All response formats confirmed
- [ ] Error handling documented
- [ ] Authentication mechanism confirmed
- [ ] Rate limiting policy documented
- [ ] Date/time formats specified
- [ ] Enum values finalized
- [ ] Security requirements documented
- [ ] Testing credentials provided
- [ ] Production URL provided

**Approved by**: _________________ **Date**: _________

## Contact & Support

For questions about SDK requirements, contact:
- iOS Team Lead: [Name]
- Backend Team Lead: [Name]
- Project Manager: [Name]
