const express = require('express');
const app = express();
app.use(express.json());

const provinciasRoutes = require('./routes/provincias');
const { lstat } = require('fs');
app.use('/api/provincias', provinciasRoutes);
//un cambio

app.listen(3031, () => {
  console.log('Servidor corriendo en puerto 3031');
});lstat