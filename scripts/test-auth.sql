-- Teste rápido autenticação para status.ps1
SET SERVEROUTPUT ON
DECLARE
  v_token VARCHAR2(1000);
  v_refresh VARCHAR2(1000);
  v_id NUMBER;
BEGIN
  DBMS_OUTPUT.PUT_LINE('Testando login admin...');
  pkg_autenticacao.registrar_login(
    'joao.silva@email.com', 
    '123456', 
    '127.0.0.1', 
    'status.ps1', 
    v_token, 
    v_refresh, 
    v_id
  );
  DBMS_OUTPUT.PUT_LINE('✅ OK! ID='||v_id||' Token='||SUBSTR(v_token,1,30)||'...');
EXCEPTION 
  WHEN OTHERS THEN 
    DBMS_OUTPUT.PUT_LINE('❌ FALHOU: '||SQLERRM);
END;
/

