const express = require('express');
const oracledb = require('oracledb');
const bodyParser = require('body-parser');
const cors = require('cors');
const path = require('path');

const app = express();
const PORT = 3000;

// Configuração do banco de dados Oracle
const dbConfig = {
  user: 'system',
  password: 'root',
  connectString: 'localhost:1521/xe',
  poolMin: 2,
  poolMax: 10,
  poolIncrement: 2
};

// Middleware
app.use(cors());
app.use(bodyParser.json());
app.use(express.static(path.join(__dirname, 'public')));

// Inicializar pool de conexões
async function initDB() {
  try {
    await oracledb.createPool(dbConfig);
    console.log('Pool de conexões Oracle criado com sucesso!');
  } catch (err) {
    console.error('Erro ao criar pool de conexões:', err);
  }
}

// Função helper para executar queries
async function executeQuery(sql, params = []) {
  let connection;
  try {
    connection = await oracledb.getConnection();
    const result = await connection.execute(sql, params, { outFormat: oracledb.OUT_FORMAT_OBJECT });
    return result.rows;
  } catch (err) {
    console.error('Erro na query:', err);
    throw err;
  } finally {
    if (connection) {
      try {
        await connection.close();
      } catch (err) {
        console.error('Erro ao fechar conexão:', err);
      }
    }
  }
}

// Função helper para executar procedures
async function executeProcedure(procedureName, params = []) {
  let connection;
  try {
    connection = await oracledb.getConnection();
    
    // Construir parâmetros para a procedure
    let paramStr = '';
    const bindVars = {};
    params.forEach((param, index) => {
      paramStr += `:p${index}, `;
      bindVars[`p${index}`] = param;
    });
    // Adicionar parâmetros de saída
    paramStr += ':resultado, :id_out';
    bindVars.resultado = { type: oracledb.STRING, dir: oracledb.BIND_OUT };
    bindVars.id_out = { type: oracledb.NUMBER, dir: oracledb.BIND_OUT };
    
    const sql = `BEGIN ${procedureName}(${paramStr}); END;`;
    await connection.execute(sql, bindVars);
    
    return {
      resultado: bindVars.resultado.value,
      id_out: bindVars.id_out.value
    };
  } catch (err) {
    console.error('Erro na procedure:', err);
    throw err;
  } finally {
    if (connection) {
      try {
        await connection.close();
      } catch (err) {
        console.error('Erro ao fechar conexão:', err);
      }
    }
  }
}

// ==================== ROTAS DA API ====================

// GET /api/autores - Listar todos os autores
app.get('/api/autores', async (req, res) => {
  try {
    const sql = 'SELECT * FROM autores ORDER BY id_autor';
    const rows = await executeQuery(sql);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/livros - Listar todos os livros
app.get('/api/livros', async (req, res) => {
  try {
    const sql = `SELECT l.*, a.nome as nome_autor 
                 FROM livros l 
                 LEFT JOIN autores a ON l.id_autor = a.id_autor 
                 ORDER BY l.id_livro`;
    const rows = await executeQuery(sql);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/livros/disponiveis - Livros disponíveis
app.get('/api/livros/disponiveis', async (req, res) => {
  try {
    const sql = `SELECT l.*, a.nome as nome_autor 
                 FROM livros l 
                 LEFT JOIN autores a ON l.id_autor = a.id_autor 
                 WHERE l.quantidade_disponivel > 0 
                 ORDER BY l.titulo`;
    const rows = await executeQuery(sql);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/usuarios - Listar todos os usuários
app.get('/api/usuarios', async (req, res) => {
  try {
    const sql = 'SELECT * FROM usuarios ORDER BY nome';
    const rows = await executeQuery(sql);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/emprestimos - Listar todos os empréstimos
app.get('/api/emprestimos', async (req, res) => {
  try {
    const sql = `SELECT e.*, u.nome as nome_usuario, l.titulo as titulo_livro
                 FROM emprestimos e
                 LEFT JOIN usuarios u ON e.id_usuario = u.id_usuario
                 LEFT JOIN livros l ON e.id_livro = l.id_livro
                 ORDER BY e.data_emprestimo DESC`;
    const rows = await executeQuery(sql);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/emprestimos/ativos - Empréstimos ativos
app.get('/api/emprestimos/ativos', async (req, res) => {
  try {
    const sql = `SELECT e.*, u.nome as nome_usuario, l.titulo as titulo_livro
                 FROM emprestimos e
                 LEFT JOIN usuarios u ON e.id_usuario = u.id_usuario
                 LEFT JOIN livros l ON e.id_livro = l.id_livro
                 WHERE e.status = 'ATIVO'
                 ORDER BY e.data_emprestimo DESC`;
    const rows = await executeQuery(sql);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST /api/emprestimos - Realizar empréstimo
app.post('/api/emprestimos', async (req, res) => {
  try {
    const { id_usuario, id_livro, dias_emprestimo } = req.body;
    
    let connection;
    try {
      connection = await oracledb.getConnection();
      
      // Chamar a procedure
      const result = await connection.execute(
        `BEGIN SP_REALIZAR_EMPRESTIMO(
          p_id_usuario => :id_usuario,
          p_id_livro => :id_livro,
          p_dias_emprestimo => :dias_emprestimo,
          p_resultado => :resultado,
          p_id_emprestimo => :id_emprestimo
        ); END;`,
        {
          id_usuario: id_usuario,
          id_livro: id_livro,
          dias_emprestimo: dias_emprestimo || 7,
          resultado: { type: oracledb.STRING, dir: oracledb.BIND_OUT },
          id_emprestimo: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT }
        },
        { outFormat: oracledb.OUT_FORMAT_OBJECT }
      );
      
      res.json({
        sucesso: true,
        resultado: result.outBinds.resultado,
        id_emprestimo: result.outBinds.id_emprestimo
      });
    } finally {
      if (connection) await connection.close();
    }
  } catch (err) {
    res.status(500).json({ sucesso: false, erro: err.message });
  }
});

// POST /api/emprestimos/devolucao - Realizar devolução
app.post('/api/emprestimos/devolucao', async (req, res) => {
  try {
    const { id_emprestimo } = req.body;
    
    let connection;
    try {
      connection = await oracledb.getConnection();
      
      const result = await connection.execute(
        `BEGIN SP_REALIZAR_DEVOLUCAO(
          p_id_emprestimo => :id_emprestimo,
          p_resultado => :resultado
        ); END;`,
        {
          id_emprestimo: id_emprestimo,
          resultado: { type: oracledb.STRING, dir: oracledb.BIND_OUT }
        },
        { outFormat: oracledb.OUT_FORMAT_OBJECT }
      );
      
      res.json({
        sucesso: true,
        resultado: result.outBinds.resultado
      });
    } finally {
      if (connection) await connection.close();
    }
  } catch (err) {
    res.status(500).json({ sucesso: false, erro: err.message });
  }
});

// GET /api/dashboard - Dados para dashboard
app.get('/api/dashboard', async (req, res) => {
  try {
    let connection;
    try {
      connection = await oracledb.getConnection();
      
      const totalLivros = await connection.execute(
        'SELECT COUNT(*) as total FROM livros WHERE ativo = 1',
        [],
        { outFormat: oracledb.OUT_FORMAT_OBJECT }
      );
      
      const totalAutores = await connection.execute(
        'SELECT COUNT(*) as total FROM autores WHERE ativo = 1',
        [],
        { outFormat: oracledb.OUT_FORMAT_OBJECT }
      );
      
      const totalUsuarios = await connection.execute(
        'SELECT COUNT(*) as total FROM usuarios WHERE ativo = 1',
        [],
        { outFormat: oracledb.OUT_FORMAT_OBJECT }
      );
      
      const emprestimosAtivos = await connection.execute(
        "SELECT COUNT(*) as total FROM emprestimos WHERE status = 'ATIVO'",
        [],
        { outFormat: oracledb.OUT_FORMAT_OBJECT }
      );
      
      res.json({
        total_livros: totalLivros.rows[0].TOTAL,
        total_autores: totalAutores.rows[0].TOTAL,
        total_usuarios: totalUsuarios.rows[0].TOTAL,
        emprestimos_ativos: emprestimosAtivos.rows[0].TOTAL
      });
    } finally {
      if (connection) await connection.close();
    }
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Iniciar servidor
initDB().then(() => {
  app.listen(PORT, () => {
    console.log(`Servidor rodando em http://localhost:${PORT}`);
    console.log(`Acesse http://localhost:${PORT} para ver o sistema`);
  });
});

