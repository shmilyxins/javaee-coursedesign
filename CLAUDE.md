# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a **Traditional Chinese Medicine (TCM) Knowledge Testing System** - a full-stack educational web application for creating and managing exams, questions, and student assessments.

## Technology Stack

- **Backend**: Spring Boot 3.5.7, Java 21, MyBatis 3.0.4, JWT authentication
- **Frontend**: Vue 3.2.8, Vite 7.2.2, Element Plus 2.11.7, Axios 1.13.2
- **Database**: MySQL 8.0.25

## Development Commands

### Backend (Spring Boot)
Working directory: `back/coursedesign/`

```bash
# Run the application (default port 8080)
./mvnw spring-boot:run

# Build the project
./mvnw clean package

# Run tests
./mvnw test

# Build without tests
./mvnw clean package -DskipTests
```

### Frontend (Vue + Vite)
Working directory: `front/coursedesignfront/`

```bash
# Development server (default port 5173)
npm run dev

# Build for production
npm run build

# Preview production build
npm run serve

# Install dependencies
npm install
```

### Database Setup

1. Create MySQL database named `coursedesign`
2. Import schema from root directory: `coursedesign202301020241.sql`
3. Default database credentials (configured in `application.yml`):
   - Username: `root`
   - Password: `123456`
   - URL: `jdbc:mysql://localhost:3306/coursedesign`

## Architecture

### Directory Structure

```
coursedesign/
├── back/coursedesign/          # Spring Boot backend
│   └── src/main/java/com/course/c202301020241/
│       ├── controller/         # REST API endpoints
│       ├── service/            # Business logic layer
│       ├── mapper/             # MyBatis DAO interfaces
│       ├── model/              # Entity classes
│       ├── config/             # Configuration classes (JWT, CORS, WebSocket)
│       └── util/               # Utility classes (JwtUtil, password hashing)
├── front/coursedesignfront/    # Vue.js frontend
│   └── src/
│       ├── router/             # Vue Router configuration
│       ├── views/              # Page components
│       ├── components/         # Reusable components
│       ├── api/                # Axios instance and API calls
│       └── utils/              # Frontend utilities
└── coursedesign202301020241.sql # Database schema
```

### Backend Architecture

The backend follows a layered architecture:

1. **Controller Layer** (`controller/`): REST API endpoints organized by domain
   - `AuthController`: Login, registration, token refresh
   - `UserController`: User management
   - `QuestionController`: Question CRUD operations
   - `PaperController`, `ExamArrangementController`: Exam management
   - `ScoreController`, `StudyStatisticsController`: Analytics

2. **Service Layer** (`service/`): Business logic with `@Service` annotation
   - Interfaces and implementations for each domain
   - Transaction management

3. **Mapper Layer** (`mapper/`): MyBatis data access interfaces
   - XML mappings in `src/main/resources/mapper/*.xml`
   - Uses PageHelper for pagination

4. **Model Layer** (`model/`): Entity classes mapped to database tables

5. **Configuration** (`config/`):
   - `JwtUtil`: JWT token generation and validation (12-hour expiration)
   - `WebConfig`: CORS configuration allowing frontend on port 5173
   - `WebSocketConfig`: Real-time exam support

### Frontend Architecture

1. **Routing** (`router/router.js`): Route definitions with authentication guards
   - `/login`, `/register`: Public routes
   - `/admin/*`: Admin-only routes
   - `/user/*`: Authenticated user routes

2. **API Layer** (`api/request.js`): Axios instance with interceptors
   - Base URL: `http://localhost:8080`
   - Request interceptor: Attaches JWT token from localStorage
   - Response interceptor: Handles 401 unauthorized responses

3. **Component Organization**:
   - `views/`: Page-level components (Dashboard, ExamManagement, etc.)
   - `components/`: Reusable UI components

### Key Domain Models

- **User Management**: `user`, `user_info` tables
- **Questions**: `question`, `question_category`, `question_info`
- **Exams**: `paper`, `paper_question` (MM relation), `exam_arrangement`, `exam_record`
- **Scoring**: `score`, `study_statistics`, `score_statistics`
- **Learning Features**: `wrong_questions`, `favorite_questions`, `discussions`

### Authentication Flow

1. User logs in via `AuthController.login()`
2. Backend validates credentials and returns JWT token
3. Frontend stores token in `localStorage`
4. Axios interceptor attaches token to all subsequent requests
5. Backend validates JWT via `JwtUtil.validateToken()`
6. Token refresh mechanism when expiration approaches (30-minute threshold)

### Configuration Files

- **`application.yml`**: Main Spring Boot configuration
  - Server port: 8080
  - Database connection (dev/prod profiles)
  - JWT settings (secret, expiration: 12 hours)
  - MyBatis mapper locations
  - Logging configuration

- **`vite.config.js`**: Vite build configuration (minimal, uses defaults)

### Environment Profiles

- **dev** (default): Database `coursedesign`, shorter JWT secret
- **prod**: Database `coursedesign_prod`, JWT secret from env var `JWT_SECRET`
