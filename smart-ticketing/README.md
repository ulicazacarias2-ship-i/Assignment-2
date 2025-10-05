# Smart Public Transport Ticketing System (Ready-to-run)

This package contains a complete ready-to-run project skeleton for the Smart Public Transport Ticketing System.

## Contents
- Six Ballerina microservices (Passenger, Ticketing, Payment, Notification, Transport, Admin)
- MongoDB for persistence
- Kafka & Zookeeper for event-driven messaging
- Docker Compose to run the entire system

## How to run
1. Install Docker and Docker Compose.
2. From the project root run:
   ```
   docker-compose up --build
   ```
3. Use the endpoints:
   - Passenger register / buy ticket: http://localhost:8081/passenger/...
   - Transport addTrip/updateSchedule: http://localhost:8083/transport/...
   - Admin report: http://localhost:8084/admin/report

## Notes
- This project uses Ballerina code examples. Ensure Ballerina is installed if you want to run services outside Docker.
- The included services use MongoDB at mongodb://mongo:27017 and Kafka at kafka:9092 inside Docker Compose.
