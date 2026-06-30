const express = require('express');
const router = express.Router();
const { authenticate } = require('../middleware/auth');

const auth = require('../controllers/authController');
const pets = require('../controllers/petController');
const assessment = require('../controllers/assessmentController');
const ai = require('../controllers/aiController');
const clinic = require('../controllers/clinicController');

// Auth
router.post('/auth/register', auth.register);
router.post('/auth/login', auth.login);
router.get('/auth/profile', authenticate, auth.getProfile);

// Pets (dog/cat only)
router.get('/pets', authenticate, pets.getPets);
router.get('/pets/:id', authenticate, pets.getPet);
router.post('/pets', authenticate, pets.addPet);
router.put('/pets/:id', authenticate, pets.updatePet);
router.delete('/pets/:id', authenticate, pets.deletePet);
router.post('/vaccinations', authenticate, pets.addVaccination);

// Assessments
router.post('/assessments', authenticate, assessment.createAssessment);
router.post('/assessments/scan', authenticate, assessment.scanPetPhoto);
router.get('/assessments', authenticate, assessment.getAssessments);
router.get('/assessments/symptoms', authenticate, assessment.getSymptomList);

// AI Assistant
router.post('/ai/chat', authenticate, ai.chat);
router.get('/ai/history', authenticate, ai.getChatHistory);

// Clinics
router.get('/clinics', authenticate, clinic.getClinics);

module.exports = router;
