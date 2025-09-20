# AttendAI Demo Guide

## Quick Demo Script

### Prerequisites
1. Run `flutter pub get` to install dependencies
2. Run `flutter run` to start the application
3. Make sure location permissions are granted when prompted

### Demo Accounts

**Teachers:**
- T1: Dr. Sarah Johnson
- T2: Prof. Michael Chen

**Students:**
- S1: Alice Smith (2024001)
- S2: Bob Wilson (2024002)
- S3: Carol Davis (2024003)
- S4: David Brown (2024004)
- S5: Emma Johnson (2024005)
- S6: Frank Miller (2024006)
- S7: Grace Lee (2024007) - *Has poor attendance for demo*
- S8: Henry Wang (2024008) - *Has poor attendance for demo*

**Admin:**
- A1: Admin User

### Step-by-Step Demo

#### 1. Initial Setup (1 minute)
1. Launch the app
2. On login screen, enable \"Demo Mode\" toggle (this bypasses GPS restrictions)
3. Login as Teacher (T1 - Dr. Sarah Johnson)

#### 2. Teacher Flow - Start Session (2 minutes)
1. On Teacher Dashboard, you'll see today's schedule
2. Click \"Start\" on any period (e.g., CS101 - Computer Programming)
3. The app will request location permission - grant it
4. Session starts successfully
5. Click \"View Roster\" to see the live attendance screen
6. Note the session is now \"LIVE\" with 0/8 students present

#### 3. Student Flow - Mark Attendance (3 minutes)
1. **Without closing the teacher screen**, open a second instance or use web/desktop
2. Login as Student (S1 - Alice Smith)
3. On Student Dashboard, you'll see the \"Active Session\" card
4. Click \"Mark Attendance\"
5. The location check will pass (due to Demo Mode)
6. Click \"Mark Present\" - biometric authentication will be simulated
7. Success! Attendance marked

#### 4. Real-time Updates (1 minute)
1. Return to the teacher's live roster screen
2. Refresh or wait a moment - you'll see Alice Smith now shows as \"PRESENT\"
3. The attendance count updates to 1/8 students present
4. The progress bar and percentage update in real-time

#### 5. Multiple Students (2 minutes)
1. Repeat the student login process with S2 (Bob Wilson) and S3 (Carol Davis)
2. Each time, mark their attendance
3. Watch the teacher's roster update in real-time
4. Notice each student shows their marked time and proximity

#### 6. End Session (1 minute)
1. On teacher's live roster, click \"End Session\"
2. Confirm the action
3. Session status changes to \"ENDED\"
4. Students can no longer mark attendance for this session

#### 7. Teacher Analytics (2 minutes)
1. Go back to Teacher Dashboard
2. Click history icon to view \"Session History\"
3. See the completed session with attendance percentage
4. Click on the session to see detailed roster with individual student data

#### 8. Student Dashboard (2 minutes)
1. Login as Student (S1 - Alice Smith)
2. Click analytics icon to view \"Student Dashboard\"
3. See overall attendance percentage with pie chart
4. View subject-wise attendance in bar chart format
5. See faculty-wise attendance statistics
6. Notice absence summary with warnings if applicable

#### 9. Admin Dashboard (3 minutes)
1. Login as Admin (A1 - Admin User)
2. **Overview Tab:**
   - System statistics (total students, faculty, sessions)
   - Overall attendance percentage
   - Alerts for students with >5 days absent (Grace Lee & Henry Wang)

3. **Students Tab:**
   - Scrollable list of all students
   - Attendance percentages with color coding
   - Warning icons for students with excessive absences
   - Sorted by attendance percentage (worst first)

4. **Faculty Tab:**
   - List of all teachers
   - Class average attendance percentages
   - Total sessions conducted

#### 10. Demo Features (1 minute)
1. Toggle Demo Mode on/off to see GPS restrictions
2. In teacher menu, enable \"QR Mode\" to see QR code options
3. Try the CSV export feature (simulated)
4. Test the refresh functionality across all screens

### Key Features Demonstrated

✅ **Teacher Features:**
- Dashboard with today's schedule
- Start/end attendance sessions with GPS center
- Real-time live roster with attendance tracking
- Session history with detailed analytics
- QR code generation for fallback attendance

✅ **Student Features:**
- Dashboard showing active sessions
- Proximity-based attendance marking
- Biometric authentication simulation
- Personal analytics with charts
- Subject-wise and faculty-wise performance

✅ **Admin Features:**
- System overview with key metrics
- Student performance monitoring
- Faculty effectiveness tracking
- Alerts for at-risk students
- Data export capabilities

✅ **Technical Features:**
- Real-time updates using streams
- GPS proximity validation
- Demo mode for testing
- Local data persistence with Hive
- Clean architecture with repositories
- Material Design 3 UI

### Sample Data
The app comes pre-loaded with:
- 2 teachers, 8 students, 1 admin
- Full weekly timetable (Monday-Friday)
- 5 days of historical attendance data
- Realistic attendance patterns
- Students S7 & S8 have poor attendance for alert demonstrations

### Performance Notes
- All data is stored locally using Hive
- Real-time updates use Dart streams
- GPS accuracy set to high precision
- Biometric auth with fallback to PIN
- Optimized for quick demo presentation

### Troubleshooting
- **Location issues**: Enable Demo Mode
- **Biometric issues**: Will fallback to allow access
- **No data**: App auto-seeds on first launch
- **Slow updates**: Use refresh buttons or restart

Total demo time: **~18 minutes** for full walkthrough
Minimal demo time: **~8 minutes** for core features only