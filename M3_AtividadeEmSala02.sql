-- PARA ESTA ATIVIDADE, EFETUE AS SEGUINTES ETAPAS (usando o MySQL):
--	1. Execute o Script da aula 11 "AULA11_ClinicaVet_CriacaoEsquema-InsercaoDados.sql"
-- 	2. EFETUE A CRIAÇÃO DE PROCEDIMENTOS ARMAZENADOS PARA CADA UM DOS ITENS ABAIXO
		-- Para cada item apresente: procedimento armazendao, e código para teste.

use clinica_vet;
			
-- EXERCÍCIOS:

-- 1 Crie um stored procedure que insira um novo registro na tabela Endereco e 

DELIMITER //
CREATE PROCEDURE novoRegistroEndereco(
in p_id_tutor int,
in p_cep varchar(12),
in p_rua varchar(100),
in p_numero int,
in p_complemento varchar(50),
in p_cidade varchar(50),
in p_uf varchar(2),
OUT p_idGerado INT
)
COMMENT 'Insere um novo registro na tabela Endereco'
BEGIN
	insert into Tutor_endereco (id_tutor, cep, rua, numero, complemento, cidade, uf)
    VALUES (p_id_tutor, p_cep, p_rua, p_numero, p_complemento, p_cidade, p_uf);
END //
DELIMITER ;

call novoRegistroEndereco(9, '31000000', 'Rua K', 715, 'Casa', 'Balneario Camboriu', 'SC');
select * from Tutor_endereco;

select * from Tutor_endereco;

-- 2 Crie um stored procedure que atualize o email de um responsável com base no seu código.

DELIMITER //
create procedure sp_atualizarEmail(
in p_email varchar(200),
in p_idTutor int
)
BEGIN
	update Tutor
    set email = p_email where id = p_idTutor;
END //

DELIMITER ;

CALL sp_atualizarEmail('monster.branco@example.com', 4);
SELECT * from Tutor where id = 4;

-- 4 Faça um stored procedure para excluir um responsável. 
-- Excluir seus pets e endereços

DELIMITER //
create procedure sp_excluirResponsavel(in p_idTutor int) 
BEGIN
	declare exit handler for sqlexception
    BEGIN
		rollback;
        signal sqlstate '45000'
			set message_text = 'erro ao excluir o responsavel e seus dados relacionados';
	END;
    START transaction;
    delete from Animal where id_tutor = p_idTutor;
    delete from Tutor_endereco where id_tutor = p_idTutor;
    delete from Tutor where id = p_idTutor;
    COMMIT;
END //
DELIMITER ;

call sp_excluirResponsavel(7);
select * from Tutor;

-- 5 Faça um stored procedure que liste todas as consultas agendadas para uma data específica.
--   Deve retornar os campos data da consulta, nome do responsavel, 
--   nome do pet, telefone do responsavel e nome do veterinario 

DELIMITER //
drop procedure if exists sp_consultasAgendada;

create procedure sp_consultasAgendada(
in p_dt date
)
BEGIN
	select 
    a.nome as nomeAnimal,
    v.nome as nomeVet,
    t.nome as nomeTutor,
    t.fone as numeroTelefone,
    c.dt,
    c.horario
	from
    Consulta c
    left join
	animal a on c.id_animal = a.id
    left join 
    veterinario v on c.id_vet = v.id
    left join
    tutor t on a.id_tutor = t.id
    where
    c.dt = p_dt
    order by c.horario;
END//
DELIMITER ;

call sp_consultasAgendada('2024-05-10');

-- 6 Crie um stored procedure que receba os dados do veterinario por parâmetro, armazene na tabela “veterinario” e retorne todos os dados da tabela.

DELIMITER //
create procedure sp_dadosVet(
in p_nome varchar(100),
in p_crmv varchar(20),
in p_email varchar(200),
in p_fone varchar(16),
in p_especialidade varchar(100)
)
BEGIN
	insert into Veterinario(nome, crmv, email, fone, especialidade)
    values (p_nome, p_crmv, p_email, p_fone, p_especialidade);
    
    select * from Veterinario;
END//
DELIMITER ;

-- 7 Crie um stored procedure para adicionar um novo pet, associando-o a um responsável existente.

DELIMITER //

drop procedure sp_adicionarPet;

create procedure sp_adicionarPet(
in p_id_tutor int,
in p_nome varchar(100),
in p_peso decimal(5,2),
in p_raca varchar(100),
in p_especie varchar(100),
in p_cor varchar(100),
in p_sexo varchar(10),
in p_data_nasc date
)
BEGIN
	insert into Animal(id_tutor, nome, peso, raca, especie, cor, sexo, data_nasc)
    values (p_id_tutor, p_nome, p_peso, p_raca, p_especie, p_cor, p_sexo, p_data_nasc);
   
END//
DELIMITER ;

call sp_adicionarPet(4, 'Mimi', 4.7, 'vira-lata', 'felina', 'cinza', 'Fêmea', '2016-11-14');
select * from animal;

-- 8 Escreva um stored procedure que conte quantos pets um determinado responsável possui.
DELIMITER //


create procedure sp_quantdPets(
in p_id_tutor int,
out total int
)
BEGIN 
	select count(*)
    into total
    from Animal
    where p_id_tutor = id_tutor;
END //
DELIMITER ;

call sp_quantdPets(4, @total);

select @total as total;
		
-- 9 Desenvolva um stored procedure que apresente todos os veterinários de uma determinada especialidade.

DELIMITER //

create procedure sp_VetEspecialidade(
in p_especialidade VARCHAR(100)
)
BEGIN
	select nome
    from Veterinario
    where especialidade = p_especialidade;
END //
DELIMITER ;

call sp_VetEspecialidade('Cardiologia');


-- 10 Crie um stored procedure que atualize o endereço de um veterinário. 
DELIMITER //

-- drop procedure sp_atualizarEndereco;

create procedure sp_atualizarEndereco(
in p_id_endereco INT,
in p_cep VARCHAR(12),
in p_rua VARCHAR(100),
in p_numero INT,
in p_complemento VARCHAR(50),
in p_cidade VARCHAR(50),
in p_uf VARCHAR(2)
)
BEGIN
	update Veterinario_endereco 
    set
    cep = p_cep,
	rua = p_rua,
    numero = p_numero,
    complemento = p_complemento,
    cidade = p_cidade,
    uf = p_uf
    where
    id = p_id_endereco;
END //
DELIMITER ;

call sp_atualizarEndereco(1, '888888888', 'rua onde judas perdeu as botas', '111', 'apartamento', 'camboriu', 'sc');
select * from Veterinario_endereco;

-- 11 Faça um stored procedure que calcule a idade atual de um pet.
DELIMITER //

-- drop procedure sp_calculoIdade;

create procedure sp_calculoIdade
(
in p_idPet INT,
out p_idade int
)
BEGIN
	select 
    TIMESTAMPDIFF(year, data_nasc, curdate()) 
    into p_idade 
    FROM Animal
    where id = p_idPet;
END //
DELIMITER ;

call sp_calculoIdade(1, @calcularIdade);
select @calcularIdade as idade;

-- 12 Crie stored procedure que retorne todos os endereços em uma cidade específica.
DELIMITER //

-- drop procedure sp_enderecoCidade;

create procedure sp_enderecoCidade
(
in p_cidade varchar(50)
)
BEGIN
	select 
    t.cep,
    t.rua,
    t.numero,
    t.complemento, 
    t.cidade,
    t.uf,
    'Tutor' as tipo_registro,
    r.nome as nome_referencia
    FROM Tutor_endereco t
    join 
    Tutor r on t.id_tutor = t.id
    where t.cidade = p_cidade    
    UNION ALL
    
    select 
	v.cep,
    v.rua,
    v.numero,
    v.complemento, 
    v.cidade,
    v.uf,
    'Veterinario' as tipo_registro,
    a.nome as nome_referencias
    FROM Veterinario_endereco v
    join
    Veterinario a on v.id_vet = v.id
    where v.cidade = p_cidade;
END //
DELIMITER ;

call sp_enderecoCidade('São Paulo');

-- 13 Desenvolva stored procedure que associe um pet existente a um novo responsável.
DELIMITER //
create procedure sp_associarPetResp(
in p_id_pet INT,
in p_id_tutor INT
)
BEGIN
	UPDATE Animal
    set 
    id_tutor = p_id_tutor
    where
    id = p_id_pet;
END //
DELIMITER ;

call sp_associarPetResp (14, 2); 
select * from Animal;

-- 14 Elabore um stored procedure que apresente todas as consultas agendadas de um determinado veterinário.
DELIMITER //

-- drop procedure sp_consultarConsultas;

create procedure sp_consultarConsultas(
in p_id_vet int
)
BEGIN
	select * 
    from Consulta
    where id_vet = p_id_vet;
END //
DELIMITER ;

call sp_consultarConsultas(1);

-- 15 Crie um stored procedure para Buscar Responsável pelo Pet. Desenvolva uma função que retorne o nome do responsável pelo nome do pet.
DELIMITER //
-- drop procedure sp_buscarResp;
create procedure sp_buscarResp(
in p_nome_pet varchar(100)
)
begin
	select t.* from tutor t
    join
    Animal a on t.id = a.id_tutor
    where
    a.nome = p_nome_pet;
END //
DELIMITER ;

call sp_buscarResp('Lola');

-- 16 Desenvolva um stored procedure que recebe o CPF de um responsável e retorna seu nome se ele existir na base de dados; caso contrário, retorna uma mensagem "Responsável não encontrado".
DELIMITER //
create procedure sp_consultaCPF(
in p_cpf varchar(12),
out p_nomeTutor varchar(100)
)
BEGIN
	select 
    ifnull(
		(
        select nome
		from Tutor
		where
		cpf = p_cpf
        limit 1
        ), 'responsavel nao encontrado'
    )
    into p_nomeTutor;
END //
DELIMITER ;

call sp_consultaCPF('12345678901', @nomeTutor);
select @nomeTutor;

-- 17 Crie um stored procedure que receba um código de veterinário e retorne o total de consultas realizadas por ele.
DELIMITER //
create procedure sp_consultaIDVet(
in p_id_Vet INT,
out p_numConsultas INT
)
BEGIN
	select count(*) 
    into p_numConsultas 
    from Consulta 
    where id_vet = p_id_vet;
END //
DELIMITER ;

call sp_consultaIDVet(4, @numConsultas);
select @numConsultas

