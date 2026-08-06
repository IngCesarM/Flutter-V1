const express = require('express');
const sql = require('mssql');
const cors = require('cors');

const app = express();
app.use(express.json()); // Permite recibir datos en formato JSON
app.use(cors());

// 1. Configuración de tu SQL Server
const configuracionBD = {
  user: 'SA', // Tu usuario de SQL Server
  password: '12345678', // Tu contraseña
  server: 'localhost', // 'localhost' si está en tu misma PC
  database: 'DBDistintivo', // El nombre de tu base de datos
  options: {
    encrypt: false, // Depende de tu servidor, en pruebas suele ser false
    trustServerCertificate: true
  }
};

const poolPromise = new sql.ConnectionPool(configuracionBD)
  .connect()
  .then(pool => {
    console.log('Conectado a SQL Server');
    return pool;
  })
  .catch(err => console.log('Error de conexión a la base de datos: ', err));

// 1. Obtener la lista de Estados
app.get('/api/estados', async (req, res) => {
    console.log("-> Peticion GET a /api/estados recibida");
    try {
        const pool = await poolPromise; // Tu conexión a DBDistintivo
        const result = await pool.request()
            .execute('sp_tblTipoEstadoList'); 
        console.log("<- Enviando " + result.recordset.length + " estados");
        res.json(result.recordset);
    } catch (err) {
        console.error("Error en /api/estados:", err);
        res.status(500).send({ message: err.message });
    }
});

// 2. Obtener Ciudades filtradas por Estado
app.get('/api/ciudades/:idEstado', async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request()
            .input('Id_estado', sql.VarChar(7), req.params.idEstado)
            .execute('sp_tblTipoCiudadList');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).send({ message: err.message });
    }
});

// 3. Obtener Colonias filtradas por Estado y Ciudad
app.get('/api/colonias/:idEstado/:idCiudad', async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request()
            .input('Id_estado', sql.VarChar(7), req.params.idEstado)
            .input('Id_ciudad', sql.VarChar(7), req.params.idCiudad)
            .execute('sp_tblTipoColoniaList');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).send({ message: err.message });
    }
});
// 4. Guardar o actualizar la Empresa
app.post('/api/empresas', async (req, res) => {
    try {
        const pool = await poolPromise;
        
        // 1. Validar que no exista una empresa con el mismo nombre
        const checkRequest = pool.request();
        checkRequest.input('Nombre', sql.VarChar, req.body.Nombre);
        const checkResult = await checkRequest.query('SELECT 1 FROM tblTipoEmpresa WHERE Nombre = @Nombre');
        if (checkResult.recordset.length > 0) {
            return res.status(400).json({ success: false, message: 'Ya existe una empresa con ese nombre' });
        }

        const request = pool.request();
        
        // Mapear los datos que vienen de Flutter hacia el Stored Procedure
        request.input('IdTipoEmpresa', sql.BigInt, req.body.IdTipoEmpresa || 0); // 0 si es nuevo
        request.input('Nombre', sql.VarChar, req.body.Nombre);
        request.input('Calle', sql.VarChar, req.body.Calle);
        request.input('NumeroInterior', sql.VarChar, req.body.NumeroInterior);
        request.input('NumeroExterior', sql.VarChar, req.body.NumeroExterior);
        request.input('CodigoPostal', sql.VarChar, req.body.CodigoPostal);
        request.input('IdEstado', sql.BigInt, req.body.IdEstado);
        request.input('IdCiudad', sql.BigInt, req.body.IdCiudad);
        request.input('IdColonia', sql.BigInt, req.body.IdColonia);
        request.input('Telefono', sql.VarChar, req.body.Telefono);
        request.input('Contacto', sql.VarChar, req.body.Contacto);
        request.input('TelefonoContacto', sql.VarChar, req.body.TelefonoContacto);
        request.input('VC1', sql.VarChar, null);
        request.input('VC2', sql.VarChar, null);
        request.input('VC3', sql.VarChar, null);
        request.input('VC4', sql.VarChar, null);
        request.input('IN1', sql.VarChar, null);
        request.input('IN2', sql.VarChar, null);
        request.input('IN3', sql.VarChar, null);
        request.input('IN4', sql.VarChar, null);
       // --- 3. DATOS DE CONTROL Y AUDITORÍA ---
        request.input('Estatus', sql.Int, req.body.Estatus || 1); // Asignamos 1 (Activo) por defecto
        request.input('Comentario', sql.VarChar, req.body.Comentario || null);
        request.input('IpConfig', sql.VarChar, req.body.IpConfig || '0.0.0.0');
        request.input('Usuario', sql.VarChar, req.body.Usuario || 'App_Flutter');

        const result = await request.execute('sp_tblTipoEmpresa');
      res.json({ 
            success: true, 
            message: 'Empresa guardada correctamente', 
            id: result.recordset[0] 
        });

    } catch (err) {
        console.error("Error al guardar empresa:", err);
        res.status(500).send({ success: false, message: err.message });
    }
});
// 3. Encender la API en el puerto 3000
app.listen(3000, () => {
  console.log('API funcionando en http://0.0.0.0:3000');
});