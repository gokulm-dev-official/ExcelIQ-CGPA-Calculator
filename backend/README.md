# ExcelIQ MongoDB Backend

A high-performance Node.js backend for ExcelIQ, providing cloud synchronization for academic records.

## Features
- **User Management**: Automatic profile creation and synchronization.
- **Semester CRUD**: Full support for adding, updating, and deleting academic results.
- **GPA Analytics**: Server-side CGPA and GPA trend calculation.
- **Data Persistence**: Robust MongoDB storage with Mongoose schemas.
- **Health Monitoring**: Built-in health check and connection status reporting.

## Tech Stack
- **Node.js**: Main runtime.
- **Express**: REST API framework.
- **MongoDB**: Database for student records.
- **Mongoose**: Modeling and validation layer.

## Setup Instructions

1. **Install Dependencies**:
   ```bash
   cd backend
   npm install
   ```

2. **Configure Environment**:
   Edit `.env` or create one:
   ```env
   MONGODB_URI=mongodb://localhost:27017/exceliq
   PORT=5000
   ```

3. **Run the Server**:
   ```bash
   npm start
   ```

## API Endpoints

### Authentication
- `POST /api/auth/login` - Upsert user profile.
- `GET /api/auth/profile/:email` - Fetch profile.

### Semesters
- `GET /api/semesters/:email` - Get all semesters.
- `POST /api/semesters` - Save/Update a semester.
- `DELETE /api/semesters/:email/:semNumber` - Delete record.

### Analytics
- `GET /api/analytics/:email` - Get CGPA, credits, and trends.

### System
- `GET /api/health` - Check backend status.
