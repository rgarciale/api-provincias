const ibmiService = require('../services/ibmiToolkitService');

exports.create = async (req, res) => {
    try {
        const result = await ibmiService.callProgram('PROVINCIAS', req.body);
        res.json(result);
    } catch (error) {
        res.status(500).json({ error: 'Error creando provincia', detalle: error });
    }
};

exports.read = async (req, res) => {
    try {
        const result = await ibmiService.callProgram('PROVINCIAS', req.body);
        res.json(result);
    } catch (error) {
        res.status(500).json({ error: 'Error creando provincia', detalle: error });
    }
};


exports.update = async (req, res) => {
    try {
        const result = await ibmiService.callProgram('PROVINCIAS', req.body);
        res.json(result);
    } catch (error) {
        res.status(500).json({ error: 'Error creando provincia', detalle: error });
    }
};


exports.delete = async (req, res) => {
    try {
        const result = await ibmiService.callProgram('PROVINCIAS', req.body);
        res.json(result);
    } catch (error) {
        res.status(500).json({ error: 'Error creando provincia', detalle: error });
    }
};