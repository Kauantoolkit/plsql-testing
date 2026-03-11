@echo off
D:\banco_oracle\dbhomeXE\bin\sqlplus.exe system/root@xe << EOF
@banco_dados\01_criar_tabelas.sql
@banco_dados\02_sequencias.sql
@banco_dados\03_constraints.sql
@banco_dados\04_inserir_dados_teste.sql
@plsql_objects\pacote_autores.sql
@plsql_objects\pacote_livros.sql
@plsql_objects\pacote_emprestimos.sql
@plsql_objects\funcoes_utilitarias.sql
@plsql_objects\triggers_auditoria.sql
EXIT
EOF

