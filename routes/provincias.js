const express = require('express');
const router = express.Router();
const provinciasController = require('../controllers/provinciasController');

router.post('/', provinciasController.create);
router.get('/', provinciasController.read);
router.put('/', provinciasController.update);
router.delete('/', provinciasController.delete);

module.exports = router;