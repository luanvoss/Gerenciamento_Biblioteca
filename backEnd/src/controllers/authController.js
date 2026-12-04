
const usuariosModel = require("../models/usuariosModel");
const {gerarHashSenha, verificarHashSenha } = require("../util/hash");
const {criptografia} = require("../util/criptografia")
const jwt = require("jsonwebtoken");

const login = async (req, res) => {
    try {
        const { Email, senha } = req.body;

        if (!Email || !senha) {
            return res.status(400).json({
                mensagem: "Informe o e-mail e a senha"
            });
        }

        const usuarios = await usuariosModel.buscarTodos();

        const usuario = usuarios.find(
            usuario => usuario.Email === Email
        );

        if (!usuario) {
            return res.status(401).json({
                mensagem: "E-mail ou senha inválidos"
            });
        }

        const senhaCorreta = await verificarHashSenha(senha, {
            saltArmazenado: usuario.senha_salt,
            hashSenhaArmazenado: usuario.senha_hash
        });

        if (!senhaCorreta) {
            return res.status(401).json({
                mensagem: "E-mail ou senha inválidos"
            });
        }

        const token = jwt.sign(
            {
                Id_Usuario: usuario.Id_Usuario,
                Tipo_Usuario: usuario.Tipo_Usuario
            },
            process.env.JWT_SECRET,
            {
                subject: String(usuario.id),
                expiresIn: process.env.JWT_EXPIRES_IN
            }
        );

        return res.json({
            mensagem: "Login realizado com sucesso",
            token,
            usuario: {
                Id_Usuario: usuario.Id_Usuario,
                Nome_Completo: usuario.Nome_Completo,
                Email: usuario.Email,
                Tipo_Usuario: usuario.Tipo_Usuario
            }
        });

    } catch (error) {
        console.error("Erro ao realizar login:", error);

        return res.status(500).json({
            mensagem: "Erro ao realizar login"
        });
    }
};

const cadastrar = async (req,res) =>{
try {
        const {
            Nome_Completo,
            CPF,
            Email,
            Telefone,
            Data_Nascimento,
            senha
        } = req.body;

        if (!Nome_Completo || !CPF || !Email || !Telefone || !senha) {
            return res.status(400).json({
                error: "Preencha todos os campos obrigatórios"
            });
        }

        const { salt, hash } = await gerarHashSenha(senha);

        const {
            iv,
            tag,
            valorCriptografado: cpfCriptografado
        } = criptografar(CPF);

        await usuariosModel.criar({
            Nome_Completo,
            CPF: cpfCriptografado,
            cpf_iv: iv,
            cpf_tag: tag,
            Email,
            Telefone,
            Data_Nascimento,
            senha_hash: hash,
            senha_salt: salt,
            Tipo_Usuario: "usuario"
        });

        return res.status(201).json({
            mensagem: "Usuário criado com sucesso",
            Tipo_Usuario: "usuario"
        });

    } catch (error) {
        console.error(error);
        return res.status(500).json({
            error: "Erro ao criar usuário"
        });
    }
};






module.exports = {
    login,
    cadastrar
};
