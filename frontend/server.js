const express = require('express');
const oracledb = require('oracledb');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const bodyParser = require('body-parser');
const cors = require('cors');
const rateLimit = require('express-rate-limit');
const path = require('path');
const crypto = require('crypto');

const JWT_SECRET = 'sua-chave-jwt-super-secreta-biblioteca-2024'; // Mudar em produção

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

// Rate limit login (5 tentativas/15min)
const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutos
  max: 5,
  message: 'Muitas tentativas. Tente novamente em 15 minutos.'
});

// Middleware JWT Auth
async function authenticateToken(req, res, next) {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1]; // Bearer TOKEN
  
  if (!token) {
    return res.status(401).json({ error: 'Token de acesso requerido' });
  }

  let connection;
  try {
    connection = await oracledb.getConnection();
    
    // Chamar pkg_autenticacao.validar_token
    const result = await connection.execute(
      `DECLARE
         v_id_usuario NUMBER;
       BEGIN
         v_id_usuario := pkg_autenticacao.validar_token(:p_token);
         :p_id_usuario := v_id_usuario;
       END;`,
      {
        p_token: token,
        p_id_usuario: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT }
      }
    );
    
    if (!result.outBinds.p_id_usuario) {
      return res.status(403).json({ error: 'Token inválido ou expirado' });
    }
    
    req.user = { id: result.outBinds.p_id_usuario };
    next();
  } catch (err) {
    return res.status(403).json({ error: 'Falha na autenticação' });
  } finally {
    if (connection) await connection.close();
  }
}

// Middleware RBAC
function requireRole(roles) {
  return (req, res, next) => {
    const userRole = req.user.role; // Popular via /me
    if (!roles.includes(userRole)) {
      return res.status(403).json({ error: 'Permissão insuficiente' });
    }
    next();
  };
}

// Middleware
app.use(cors());
app.use(bodyParser.json());
app.use(express.static(path.join(__dirname, 'public')));

// Rate limit para login
app.use('/api/login', loginLimiter);

// ==================== AUTH ENDPOINTS ====================

// POST /api/login - Autenticação principal
app.post('/api/login', async (req, res) => {
  const { email, senha } = req.body;
  
  if (!email || !senha) {
    return res.status(400).json({ error: 'Email e senha requeridos' });
  }

  let connection;
  try {
    connection = await oracledb.getConnection();
    
    // Chamar pkg_autenticacao.registrar_login
    const result = await connection.execute(
      `BEGIN
         pkg_autenticacao.registrar_login(
           :p_email, :p_senha, :p_ip, :p_user_agent,
           :p_token, :p_refresh_token, :p_id_usuario
         );
       END;`,
      {
        p_email: email,
        p_senha: senha,
        p_ip: req.ip || req.connection.remoteAddress,
        p_user_agent: req.get('User-Agent') || 'Unknown',
        p_token: { type: oracledb.STRING, dir: oracledb.BIND_OUT, maxSize: 1000 },
        p_refresh_token: { type: oracledb.STRING, dir: oracledb.BIND_OUT, maxSize: 1000 },
        p_id_usuario: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT }
      }
    );
    
    const token = result.outBinds.p_token;
    const refreshToken = result.outBinds.p_refresh_token;
    const userId = result.outBinds.p_id_usuario;
    
    // Buscar dados do usuário
    const userData = await connection.execute(
      `SELECT u.*, p.nome as perfil, p.permissoes
       FROM usuarios u 
       JOIN perfis p ON u.id_perfil = p.id_perfil
       WHERE u.id_usuario = :id`,
      { id: userId }
    );
    
    res.json({
      sucesso: true,
      token,
      refresh_token: refreshToken,
      usuario: userData.rows[0]
    });
    
  } catch (err) {
    console.error('Login error:', err);
    res.status(err.errorNum === -20001 ? 423 : 401).json({ 
      error: err.message || 'Credenciais inválidas' 
    });
  } finally {
    if (connection) await connection.close();
  }
});

// GET /api/usuario/me - Perfil autenticado
app.get('/api/usuario/me', authenticateToken, async (req, res) => {
  try {
    const userData = await executeQuery(
      `SELECT u.*, p.nome as perfil, p.permissoes,
              COUNT(n.id_notificacao) as notificacoes_nao_lidas
       FROM usuarios u 
       LEFT JOIN perfis p ON u.id_perfil = p.id_perfil
       LEFT JOIN notificacoes n ON u.id_usuario = n.id_usuario AND n.lida = 0
       WHERE u.id_usuario = :id
       GROUP BY u.id_usuario, u.nome, u.email, u.telefone, u.tipo_usuario, 
                u.ativo, u.data_ultimo_login, p.nome, p.permissoes`,
      [req.user.id]
    );
    
    if (userData.length === 0) {
      return res.status(404).json({ error: 'Usuário não encontrado' });
    }
    
    res.json({ usuario: userData[0] });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST /api/logout - Logout
app.post('/api/logout', authenticateToken, async (req, res) => {
  try {
    // Chamar pkg_autenticacao.logout_usuario
    await executeProcedure('PKG_AUTENTICACAO.LOGOUT_USUARIO', [req.user.id]);
    res.json({ sucesso: true, mensagem: 'Logout realizado' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Proteger rotas CRUD com auth
app.use('/api/usuarios', authenticateToken);
app.use('/api/emprestimos', authenticateToken);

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

