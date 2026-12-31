const router = require('express').Router();
const { login, register, logout } = require('../controllers/auth.controller');
const { validateRequest } = require('../middleware/auth.middleware');
const { authSchema } = require('../utils/validation');

router.post('/register', validateRequest(authSchema.register), register);
router.post('/login', validateRequest(authSchema.login), login);
router.post('/logout', logout);

module.exports = router;