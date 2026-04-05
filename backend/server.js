const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json({ limit: '10mb' }));

// ─── MongoDB Connection ───
const MONGODB_URI = process.env.MONGODB_URI || 'mongodb://localhost:27017/exceliq';
mongoose.connect(MONGODB_URI)
  .then(() => console.log('✅ MongoDB connected'))
  .catch(err => console.error('❌ MongoDB error:', err));

// ─── Schemas ───
const subjectSchema = new mongoose.Schema({
  id: String,
  name: String,
  code: String,
  credits: { type: Number, default: 3 },
  grade: String,
  gradePoint: { type: Number, default: 0 },
  semNumber: Number,
  isArrear: { type: Boolean, default: false },
  category: { type: String, default: 'Core' },
});

const semesterSchema = new mongoose.Schema({
  id: String,
  semNumber: Number,
  gpa: { type: Number, default: 0 },
  totalCredits: { type: Number, default: 0 },
  isArrear: { type: Boolean, default: false },
  subjects: [subjectSchema],
  academicYear: String,
  isCompleted: { type: Boolean, default: false },
  updatedAt: { type: Date, default: Date.now },
  userEmail: { type: String, required: true, index: true },
});

const userSchema = new mongoose.Schema({
  uid: { type: String, unique: true },
  name: String,
  email: { type: String, unique: true, required: true, index: true },
  regulation: { type: String, default: '2020(R)' },
  currentSem: { type: Number, default: 1 },
  department: String,
  createdAt: { type: Date, default: Date.now },
});

const User = mongoose.model('User', userSchema);
const Semester = mongoose.model('Semester', semesterSchema);

// ─── Auth Routes ───
// Register/Login — upserts user
app.post('/api/auth/login', async (req, res) => {
  try {
    const { email, name, regulation, department } = req.body;
    if (!email) return res.status(400).json({ error: 'Email required' });

    let user = await User.findOne({ email });
    if (!user) {
      user = new User({
        uid: `user_${Date.now()}`,
        email,
        name: name || email.split('@')[0],
        regulation: regulation || '2020(R)',
        department: department || 'CSE',
      });
      await user.save();
    }
    res.json({ success: true, user });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Get user profile
app.get('/api/auth/profile/:email', async (req, res) => {
  try {
    const user = await User.findOne({ email: req.params.email });
    if (!user) return res.status(404).json({ error: 'User not found' });
    res.json({ success: true, user });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Update user profile
app.put('/api/auth/profile/:email', async (req, res) => {
  try {
    const user = await User.findOneAndUpdate(
      { email: req.params.email },
      req.body,
      { new: true }
    );
    res.json({ success: true, user });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ─── Semester CRUD ───
// CREATE semester
app.post('/api/semesters', async (req, res) => {
  try {
    const { userEmail, ...semData } = req.body;
    if (!userEmail) return res.status(400).json({ error: 'userEmail required' });

    // Upsert: update if exists for this user+semNumber, else create
    const semester = await Semester.findOneAndUpdate(
      { userEmail, semNumber: semData.semNumber },
      { ...semData, userEmail, updatedAt: new Date() },
      { upsert: true, new: true, setDefaultsOnInsert: true }
    );
    res.json({ success: true, semester });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// READ all semesters for a user
app.get('/api/semesters/:email', async (req, res) => {
  try {
    const semesters = await Semester.find({ userEmail: req.params.email })
      .sort({ semNumber: 1 });
    res.json({ success: true, semesters });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// READ single semester
app.get('/api/semesters/:email/:semNumber', async (req, res) => {
  try {
    const semester = await Semester.findOne({
      userEmail: req.params.email,
      semNumber: parseInt(req.params.semNumber),
    });
    if (!semester) return res.status(404).json({ error: 'Semester not found' });
    res.json({ success: true, semester });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// UPDATE semester
app.put('/api/semesters/:email/:semNumber', async (req, res) => {
  try {
    const semester = await Semester.findOneAndUpdate(
      {
        userEmail: req.params.email,
        semNumber: parseInt(req.params.semNumber),
      },
      { ...req.body, updatedAt: new Date() },
      { new: true }
    );
    if (!semester) return res.status(404).json({ error: 'Semester not found' });
    res.json({ success: true, semester });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// DELETE semester
app.delete('/api/semesters/:email/:semNumber', async (req, res) => {
  try {
    const result = await Semester.findOneAndDelete({
      userEmail: req.params.email,
      semNumber: parseInt(req.params.semNumber),
    });
    if (!result) return res.status(404).json({ error: 'Semester not found' });
    res.json({ success: true, message: 'Deleted' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ─── Analytics ───
app.get('/api/analytics/:email', async (req, res) => {
  try {
    const semesters = await Semester.find({ userEmail: req.params.email })
      .sort({ semNumber: 1 });

    let totalWeightedPoints = 0;
    let totalCredits = 0;
    let arrears = [];
    let gpaTrend = [];

    for (const sem of semesters) {
      gpaTrend.push({ sem: sem.semNumber, gpa: sem.gpa });
      for (const sub of sem.subjects) {
        const isPassing = !['U', 'SA', 'AB'].includes(sub.grade);
        if (isPassing) {
          totalWeightedPoints += sub.credits * sub.gradePoint;
          totalCredits += sub.credits;
        } else {
          arrears.push({ subject: sub, semester: sem.semNumber });
        }
      }
    }

    const cgpa = totalCredits > 0
      ? parseFloat((totalWeightedPoints / totalCredits).toFixed(2))
      : 0;

    res.json({
      success: true,
      analytics: {
        cgpa,
        totalCredits,
        totalSemesters: semesters.length,
        arrears,
        gpaTrend,
      },
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ─── Health Check ───
app.get('/api/health', (req, res) => {
  res.json({
    status: 'ok',
    mongo: mongoose.connection.readyState === 1 ? 'connected' : 'disconnected',
    timestamp: new Date().toISOString(),
  });
});

// ─── Start Server ───
const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
  console.log(`🚀 ExcelIQ API running on port ${PORT}`);
  console.log(`📡 MongoDB: ${MONGODB_URI}`);
});
