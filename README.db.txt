# Airbnb Database Project

## Overview
This repository contains a complete MySQL database implementation for an Airbnb-style platform. The database manages users, properties, bookings, payments, reviews, messaging, and disputes.

## Features
- 20 normalized tables with referential integrity
- Triple relationships (Booking-Guest-Property, Dispute-Booking-Users)
- Recursive relationships (Message, Review)
- 20+ sample records per table
- Comprehensive SQL script with all CREATE and INSERT statements

## Project Structure
- `/01-Concept` - ER diagram and conception phase documents
- `/02-Development` - SQL schema and data scripts
- `/03-Finalisation` - Final reports and documentation

## Technologies Used
- MySQL
- Git for version control

## How to Use
1. Run the SQL script in MySQL Workbench
2. Execute test queries to verify functionality