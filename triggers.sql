
USE pizzaria_db;

DROP FUNCTION IF EXISTS moeda;

DELIMITER $

CREATE FUNCTION moeda(v FLOAT)
RETURNS TEXT
RETURN CONCAT('R$ ', v) $

DELIMITER ;

SELECT moeda(10.99);

SELECT moeda(valor)
FROM itens_pedido;

SELECT pedido_id, pizza_id, quantidade, moeda(valor)
FROM itens_pedido;


-- VIEW

DROP VIEW IF EXISTS vw_itens;

CREATE VIEW vw_itens AS
SELECT
    pedido_id,
    pizza_id,
    quantidade,
    moeda(valor) AS valor,
    moeda(valor * quantidade) AS subtotal
FROM itens_pedido;

SELECT * FROM vw_itens;

DROP TRIGGER IF EXISTS atualizar_valor_insert;
DROP TRIGGER IF EXISTS atualizar_valor_update;
DROP TRIGGER IF EXISTS atualizar_valor_delete;

DELIMITER $

CREATE TRIGGER atualizar_valor_insert
AFTER INSERT ON itens_pedido
FOR EACH ROW
BEGIN

    UPDATE pedidos
    SET valor = (
        SELECT COALESCE(SUM(valor * quantidade), 0)
        FROM itens_pedido
        WHERE pedido_id = NEW.pedido_id
    )
    WHERE pedido_id = NEW.pedido_id;

END $

CREATE TRIGGER atualizar_valor_update
AFTER UPDATE ON itens_pedido
FOR EACH ROW
BEGIN

    UPDATE pedidos
    SET valor = (
        SELECT COALESCE(SUM(valor * quantidade), 0)
        FROM itens_pedido
        WHERE pedido_id = OLD.pedido_id
    )
    WHERE pedido_id = OLD.pedido_id;

    IF OLD.pedido_id <> NEW.pedido_id THEN

        UPDATE pedidos
        SET valor = (
            SELECT COALESCE(SUM(valor * quantidade), 0)
            FROM itens_pedido
            WHERE pedido_id = NEW.pedido_id
        )
        WHERE pedido_id = NEW.pedido_id;

    END IF;

END $

CREATE TRIGGER atualizar_valor_delete
AFTER DELETE ON itens_pedido
FOR EACH ROW
BEGIN

    UPDATE pedidos
    SET valor = (
        SELECT COALESCE(SUM(valor * quantidade), 0)
        FROM itens_pedido
        WHERE pedido_id = OLD.pedido_id
    )
    WHERE pedido_id = OLD.pedido_id;

END $

DELIMITER ;

DROP PROCEDURE IF EXISTS pedidoDeUmItem;

DELIMITER $

CREATE PROCEDURE pedidoDeUmItem(
    cli_id INT,
    piz_id INT,
    qtd INT
)
BEGIN

    INSERT INTO pedidos VALUES
    (DEFAULT, cli_id, CURDATE(), NOW(), NULL);

    SET @id_pedido = LAST_INSERT_ID();

    INSERT INTO itens_pedido VALUES
    (
        @id_pedido,
        piz_id,
        qtd,
        (SELECT valor
         FROM pizzas
         WHERE pizza_id = piz_id)
    );

END $

DELIMITER ;


-- Desafios

SELECT cliente_id INTO @cli
FROM clientes
WHERE nome = 'Thamires de Campos Luz';

SELECT pizza_id INTO @piz
FROM pizzas
WHERE nome = 'Vienense';

CALL pedidoDeUmItem(@cli, @piz, 1);



SELECT cliente_id INTO @cli
FROM clientes
WHERE nome = 'Everton Jose de Souza';

SELECT pizza_id INTO @piz
FROM pizzas
WHERE nome = 'Toscana';

CALL pedidoDeUmItem(@cli, @piz, 2);



SELECT cliente_id INTO @cli
FROM clientes
WHERE nome = 'Silvia Roberta de Jesus Garcia';

SELECT pizza_id INTO @piz
FROM pizzas
WHERE nome = 'Canadense';

CALL pedidoDeUmItem(@cli, @piz, 1);

SELECT pizza_id INTO @piz
FROM pizzas
WHERE nome = 'Cubana';

CALL pedidoDeUmItem(@cli, @piz, 2);



SELECT * FROM pedidos ORDER BY pedido_id DESC;

SELECT * FROM itens_pedido ORDER BY pedido_id DESC;

SELECT * FROM vw_itens ORDER BY pedido_id DESC;


SHOW TRIGGERS FROM pizzaria_db;
