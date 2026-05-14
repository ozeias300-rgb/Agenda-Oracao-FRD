# Security Specification - FDR Escala de Oração

## Data Invariants
1. A participant must have a valid name and phone number.
2. An hour in the schedule must be between 0 and 23.
3. Only an admin can write to the `participants`, `schedule`, and `settings` collections.
4. Any authenticated user can read the schedule and participants (to see their slot).

## Identity Logic
- `isAdmin()`: Checks if the user's UID is in an `admins` collection or matches a specific email (for bootstrap).

## "Dirty Dozen" Payloads (Denial Expected)
1. Unauthenticated user trying to read anything.
2. Non-admin user trying to create a participant.
3. Authenticated user trying to delete the entire `schedule` collection.
4. Participant record missing `phoneNumber`.
5. Shift record with `hour` = 25.
6. User trying to inject `isAdmin: true` into their profile.
7. Spoofed `authorId` on a record.
8. Requesting 1000 records in a single list (handled by client, but rules should restrict).
9. Modifying `createdAt` on an existing participant.
10. Setting a phone number with 500 characters.
11. Updating a shift with empty `participantIds`.
12. Attempting to write to a random collection `hacker_config`.
