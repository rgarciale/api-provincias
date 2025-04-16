const express = require('express');
const helmet = require('helmet');
const cors = require('cors');

const app = express();

// Middleware
app.use(express.json());
app.use(helmet());
app.use(cors());

// Routes
const provinciasRoutes = require('./routes/provincias');
app.use('/api/provincias', provinciasRoutes);

// Error Handling
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).send('Something went wrong!');
});

// Start Server
const PORT = process.env.PORT || 3031;
app.listen(PORT, () => {
  console.log(`Servidor corriendo en puerto ${PORT}`);
});
