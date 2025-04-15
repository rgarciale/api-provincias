const { Connection, ProgramCall } = require('itoolkit');
const { XMLParser } = require('fast-xml-parser');

function callProgram(programName, jsonInput) {
  return new Promise((resolve, reject) => {
    const conn = new Connection({
      transport: 'odbc',
      transportOptions: { dsn: '*LOCAL' },
    });

    const request = JSON.stringify(jsonInput);
    const pgm = new ProgramCall(programName, { lib: 'BCOINFRGL1' });

    pgm.addParam({ name: 'jsonInput', type: '5000A', value: request, varying: 'on' });
    pgm.addParam({ name: 'jsonOutput', type: '5000A', io: 'out', varying: 'on' });

    conn.add(pgm);

    conn.run((error, xml) => {
      //console.log('DEBUG request:', request);  
      //console.log('DEBUG pgm:', pgm);  
      //console.log('DEBUG pgm:', xml);  
      if (error) return reject(error);

      const parser = new XMLParser({ ignoreAttributes: false });
      const result = parser.parse(xml);
   
      const parm = result.myscript.pgm.parm;
      const salida = Array.isArray(parm) ? parm[1]?.data?.['#text'] : parm.data?.['#text'];

      try {
        const json = JSON.parse(salida);
        resolve(json);
      } catch (err) {
        reject(`Error al parsear salida JSON: ${err.message}`);
      }
    });
  });
}

module.exports = { callProgram };