--!strict
-- Animações do jogador por quadros-chave e a aparência de cada raça (chifres, asas, aura e arma).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Shared.Config)
local Efeitos = require(script.Parent.Efeitos)
local Personagem = {}

local V3 = Vector3.new
local M = Enum.Material
local rgb = Color3.fromRGB
type Quadro = { t: number, j: { [string]: { number } }, e: string? }
type Clipe = { dur: number, entra: number, sai: number, q: { Quadro } }

-- Ângulos em graus {x, y, z}. Braço: x sobe para a frente, z abre para o lado. e = "rapido" marca o golpe.
-- "Sobe" desloca o quadril {altura, frente}: dá salto, agachamento e peso ao golpe.
local CLIPES: { [string]: Clipe } = {
	ataque1 = { dur = 0.52, entra = 0.05, sai = 0.17, q = {
		{ t = 0.1, j = { RightShoulder = { 108, 0, 82 }, RightElbow = { 62, 0, 0 }, LeftShoulder = { 34, 0, -20 }, LeftElbow = { 40, 0, 0 }, Waist = { 8, -58, 0 }, Neck = { 2, 40, 0 }, Root = { 0, -14, 0 }, RightHip = { -22, 0, 6 }, LeftHip = { 34, 0, -4 }, LeftKnee = { -38, 0, 0 }, RightKnee = { -14, 0, 0 }, Sobe = { -0.22, 0.18, 0 } } },
		{ t = 0.17, e = "rapido", j = { RightShoulder = { 84, 0, -58 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { -42, 0, -34 }, LeftElbow = { 24, 0, 0 }, Waist = { -16, 56, 0 }, Neck = { 6, -36, 0 }, Root = { -4, 16, 0 }, RightHip = { 40, 0, 5 }, LeftHip = { -28, 0, -5 }, RightKnee = { -44, 0, 0 }, LeftKnee = { -8, 0, 0 }, Sobe = { -0.36, -0.5, 0 } } },
		{ t = 0.26, j = { RightShoulder = { 74, 0, -76 }, RightElbow = { 16, 0, 0 }, LeftShoulder = { -36, 0, -30 }, LeftElbow = { 28, 0, 0 }, Waist = { -15, 64, 0 }, Neck = { 7, -40, 0 }, Root = { -4, 18, 0 }, RightHip = { 39, 0, 5 }, LeftHip = { -27, 0, -5 }, RightKnee = { -44, 0, 0 }, LeftKnee = { -8, 0, 0 }, Sobe = { -0.38, -0.54, 0 } } },
		{ t = 0.38, j = { RightShoulder = { 48, 0, -30 }, RightElbow = { 34, 0, 0 }, LeftShoulder = { -8, 0, -16 }, LeftElbow = { 26, 0, 0 }, Waist = { -6, 24, 0 }, Neck = { 3, -14, 0 }, RightHip = { 20, 0, 0 }, LeftHip = { -8, 0, 0 }, RightKnee = { -24, 0, 0 }, LeftKnee = { -8, 0, 0 }, Sobe = { -0.16, -0.2, 0 } } },
	} },
	ataque2 = { dur = 0.52, entra = 0.05, sai = 0.17, q = {
		{ t = 0.1, j = { RightShoulder = { 96, 0, -88 }, RightElbow = { 54, 0, 0 }, LeftShoulder = { -38, 0, -20 }, LeftElbow = { 30, 0, 0 }, Waist = { 4, 66, 0 }, Neck = { 2, -42, 0 }, Root = { 0, 16, 0 }, RightHip = { 30, 0, 4 }, LeftHip = { -20, 0, -4 }, RightKnee = { -36, 0, 0 }, Sobe = { -0.24, 0.12, 0 } } },
		{ t = 0.17, e = "rapido", j = { RightShoulder = { 78, 0, 70 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 44, 0, -46 }, LeftElbow = { 34, 0, 0 }, Waist = { -12, -48, 0 }, Neck = { 4, 34, 0 }, Root = { -3, -16, 0 }, RightHip = { -28, 0, 5 }, LeftHip = { 42, 0, -5 }, LeftKnee = { -46, 0, 0 }, Sobe = { -0.34, -0.52, 0 } } },
		{ t = 0.26, j = { RightShoulder = { 70, 0, 88 }, RightElbow = { 14, 0, 0 }, LeftShoulder = { 36, 0, -40 }, LeftElbow = { 38, 0, 0 }, Waist = { -11, -56, 0 }, Neck = { 4, 38, 0 }, Root = { -3, -18, 0 }, RightHip = { -27, 0, 5 }, LeftHip = { 41, 0, -5 }, LeftKnee = { -46, 0, 0 }, Sobe = { -0.36, -0.55, 0 } } },
		{ t = 0.38, j = { RightShoulder = { 44, 0, 40 }, RightElbow = { 32, 0, 0 }, LeftShoulder = { 16, 0, -18 }, Waist = { -5, -20, 0 }, Neck = { 2, 14, 0 }, RightHip = { -8, 0, 0 }, LeftHip = { 20, 0, 0 }, LeftKnee = { -24, 0, 0 }, Sobe = { -0.15, -0.2, 0 } } },
	} },
	ataque3 = { dur = 0.86, entra = 0.06, sai = 0.26, q = {
		{ t = 0.13, j = { RightShoulder = { 168, 0, 20 }, RightElbow = { 66, 0, 0 }, LeftShoulder = { 160, 0, -24 }, LeftElbow = { 70, 0, 0 }, Waist = { 30, -14, 0 }, Neck = { 16, 0, 0 }, Root = { 10, 0, 0 }, RightHip = { -26, 0, 0 }, LeftHip = { 58, 0, 0 }, LeftKnee = { -86, 0, 0 }, RightKnee = { -14, 0, 0 }, Sobe = { 0.35, 0.3, 0 } } },
		{ t = 0.18, j = { RightShoulder = { 186, 0, 16 }, RightElbow = { 52, 0, 0 }, LeftShoulder = { 178, 0, -20 }, LeftElbow = { 58, 0, 0 }, Waist = { 34, -14, 0 }, Neck = { 18, 0, 0 }, Root = { 12, 0, 0 }, RightHip = { -24, 0, 0 }, LeftHip = { 66, 0, 0 }, LeftKnee = { -94, 0, 0 }, RightKnee = { -10, 0, 0 }, Sobe = { 0.6, 0.2, 0 } } },
		{ t = 0.27, e = "rapido", j = { RightShoulder = { 136, 0, -10 }, RightElbow = { 2, 0, 0 }, LeftShoulder = { 128, 0, 14 }, LeftElbow = { 8, 0, 0 }, Waist = { -56, 8, 0 }, Neck = { 34, 0, 0 }, Root = { -14, 0, 0 }, RightHip = { 66, 0, 0 }, RightKnee = { -78, 0, 0 }, LeftHip = { -22, 0, 0 }, LeftKnee = { -34, 0, 0 }, Sobe = { -0.85, -0.7, 0 } } },
		{ t = 0.5, j = { RightShoulder = { 132, 0, -10 }, RightElbow = { 8, 0, 0 }, LeftShoulder = { 124, 0, 14 }, LeftElbow = { 14, 0, 0 }, Waist = { -60, 8, 0 }, Neck = { 38, 0, 0 }, Root = { -14, 0, 0 }, RightHip = { 68, 0, 0 }, RightKnee = { -82, 0, 0 }, LeftHip = { -22, 0, 0 }, LeftKnee = { -36, 0, 0 }, Sobe = { -0.92, -0.72, 0 } } },
		{ t = 0.7, j = { RightShoulder = { 40, 0, 8 }, RightElbow = { 30, 0, 0 }, LeftShoulder = { 24, 0, -8 }, LeftElbow = { 28, 0, 0 }, Waist = { -20, 0, 0 }, Neck = { 12, 0, 0 }, RightHip = { 28, 0, 0 }, RightKnee = { -36, 0, 0 }, LeftHip = { -6, 0, 0 }, LeftKnee = { -16, 0, 0 }, Sobe = { -0.3, -0.25, 0 } } },
	} },
	garra = { dur = 0.72, entra = 0.05, sai = 0.22, q = {
		{ t = 0.14, j = { RightShoulder = { 118, 0, 98 }, RightElbow = { 84, 0, 0 }, LeftShoulder = { 112, 0, -98 }, LeftElbow = { 84, 0, 0 }, Waist = { 26, -20, 0 }, Neck = { 8, 12, 0 }, Root = { 8, 0, 0 }, RightHip = { -18, 0, 8 }, LeftHip = { 48, 0, -8 }, LeftKnee = { -62, 0, 0 }, Sobe = { -0.3, 0.4, 0 } } },
		{ t = 0.22, j = { RightShoulder = { 124, 0, 108 }, RightElbow = { 90, 0, 0 }, LeftShoulder = { 118, 0, -108 }, LeftElbow = { 90, 0, 0 }, Waist = { 31, -24, 0 }, Neck = { 10, 14, 0 }, Root = { 9, 0, 0 }, RightHip = { -18, 0, 8 }, LeftHip = { 50, 0, -8 }, LeftKnee = { -66, 0, 0 }, Sobe = { -0.36, 0.48, 0 } } },
		{ t = 0.3, e = "rapido", j = { RightShoulder = { 68, 0, -54 }, RightElbow = { 8, 0, 0 }, LeftShoulder = { 68, 0, 54 }, LeftElbow = { 8, 0, 0 }, Waist = { -36, 30, 0 }, Neck = { 22, -20, 0 }, Root = { -8, 12, 0 }, RightHip = { 58, 0, 5 }, LeftHip = { -34, 0, -6 }, RightKnee = { -60, 0, 0 }, LeftKnee = { -10, 0, 0 }, Sobe = { -0.62, -1, 0 } } },
		{ t = 0.46, j = { RightShoulder = { 56, 0, -66 }, RightElbow = { 16, 0, 0 }, LeftShoulder = { 56, 0, 66 }, LeftElbow = { 16, 0, 0 }, Waist = { -38, 35, 0 }, Neck = { 24, -23, 0 }, Root = { -8, 13, 0 }, RightHip = { 58, 0, 5 }, LeftHip = { -34, 0, -6 }, RightKnee = { -62, 0, 0 }, LeftKnee = { -10, 0, 0 }, Sobe = { -0.66, -1.05, 0 } } },
	} },
	estocada = { dur = 0.78, entra = 0.05, sai = 0.24, q = {
		{ t = 0.16, j = { RightShoulder = { 58, 0, 62 }, RightElbow = { 118, 0, 0 }, LeftShoulder = { 92, 0, -14 }, LeftElbow = { 6, 0, 0 }, Waist = { 6, -60, 0 }, Neck = { 0, 50, 0 }, Root = { 0, -18, 0 }, RightHip = { -16, 0, 10 }, LeftHip = { 34, 0, -6 }, LeftKnee = { -44, 0, 0 }, Sobe = { -0.4, 0.45, 0 } } },
		{ t = 0.26, j = { RightShoulder = { 54, 0, 70 }, RightElbow = { 126, 0, 0 }, LeftShoulder = { 96, 0, -12 }, LeftElbow = { 4, 0, 0 }, Waist = { 8, -68, 0 }, Neck = { 0, 56, 0 }, Root = { 0, -20, 0 }, RightHip = { -16, 0, 10 }, LeftHip = { 36, 0, -6 }, LeftKnee = { -48, 0, 0 }, Sobe = { -0.46, 0.52, 0 } } },
		{ t = 0.34, e = "rapido", j = { RightShoulder = { 94, 0, -6 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -52, 0, -40 }, LeftElbow = { 40, 0, 0 }, Waist = { -20, 46, 0 }, Neck = { 8, -36, 0 }, Root = { -6, 18, 0 }, RightHip = { 62, 0, 2 }, LeftHip = { -40, 0, -4 }, RightKnee = { -66, 0, 0 }, LeftKnee = { -6, 0, 0 }, Sobe = { -0.7, -1.15, 0 } } },
		{ t = 0.54, j = { RightShoulder = { 92, 0, -8 }, RightElbow = { 3, 0, 0 }, LeftShoulder = { -48, 0, -38 }, LeftElbow = { 44, 0, 0 }, Waist = { -21, 49, 0 }, Neck = { 9, -38, 0 }, Root = { -6, 19, 0 }, RightHip = { 62, 0, 2 }, LeftHip = { -40, 0, -4 }, RightKnee = { -67, 0, 0 }, LeftKnee = { -6, 0, 0 }, Sobe = { -0.72, -1.2, 0 } } },
	} },
	impacto = { dur = 1.0, entra = 0.06, sai = 0.3, q = {
		{ t = 0.2, j = { RightShoulder = { 172, 0, 24 }, RightElbow = { 60, 0, 0 }, LeftShoulder = { 172, 0, -24 }, LeftElbow = { 60, 0, 0 }, Waist = { 34, 0, 0 }, Neck = { 20, 0, 0 }, Root = { 12, 0, 0 }, RightHip = { 52, 0, 0 }, LeftHip = { 20, 0, 0 }, RightKnee = { -94, 0, 0 }, LeftKnee = { -60, 0, 0 }, Sobe = { 1.1, 0.1, 0 } } },
		{ t = 0.36, j = { RightShoulder = { 186, 0, 18 }, RightElbow = { 46, 0, 0 }, LeftShoulder = { 186, 0, -18 }, LeftElbow = { 46, 0, 0 }, Waist = { 38, 0, 0 }, Neck = { 22, 0, 0 }, Root = { 14, 0, 0 }, RightHip = { 60, 0, 0 }, LeftHip = { 26, 0, 0 }, RightKnee = { -104, 0, 0 }, LeftKnee = { -70, 0, 0 }, Sobe = { 1.7, 0, 0 } } },
		{ t = 0.46, e = "rapido", j = { RightShoulder = { 138, 0, -6 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 132, 0, 6 }, LeftElbow = { 4, 0, 0 }, Waist = { -58, 0, 0 }, Neck = { 30, 0, 0 }, Root = { -12, 0, 0 }, RightHip = { 84, 0, 10 }, LeftHip = { 84, 0, -10 }, RightKnee = { -112, 0, 0 }, LeftKnee = { -112, 0, 0 }, Sobe = { -1.25, -0.4, 0 } } },
		{ t = 0.7, j = { RightShoulder = { 136, 0, -6 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { 130, 0, 6 }, LeftElbow = { 10, 0, 0 }, Waist = { -62, 0, 0 }, Neck = { 34, 0, 0 }, Root = { -12, 0, 0 }, RightHip = { 86, 0, 10 }, LeftHip = { 86, 0, -10 }, RightKnee = { -116, 0, 0 }, LeftKnee = { -116, 0, 0 }, Sobe = { -1.32, -0.42, 0 } } },
	} },
	giro = { dur = 0.86, entra = 0.05, sai = 0.2, q = {
		{ t = 0.14, j = { Root = { 0, -70, 0 }, RightShoulder = { 74, 0, 84 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 66, 0, -54 }, Waist = { -10, -38, 0 }, Neck = { 0, 40, 0 }, RightHip = { 26, 0, 12 }, LeftHip = { 26, 0, -12 }, RightKnee = { -52, 0, 0 }, LeftKnee = { -52, 0, 0 }, Sobe = { -0.5, 0, 0 } } },
		{ t = 0.56, j = { Root = { 0, 1080, 0 }, RightShoulder = { 88, 0, 92 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 88, 0, -92 }, Waist = { -10, 14, 0 }, Neck = { 0, 0, 0 }, RightHip = { 28, 0, 20 }, LeftHip = { -18, 0, -20 }, RightKnee = { -40, 0, 0 }, LeftKnee = { -14, 0, 0 }, Sobe = { -0.3, 0, 0 } } },
		{ t = 0.7, j = { Root = { 0, 1080, 0 }, RightShoulder = { 60, 0, 78 }, RightElbow = { 12, 0, 0 }, LeftShoulder = { -36, 0, -46 }, Waist = { -22, -26, 0 }, Neck = { 6, 14, 0 }, RightHip = { 48, 0, 8 }, LeftHip = { -26, 0, -8 }, RightKnee = { -58, 0, 0 }, LeftKnee = { -22, 0, 0 }, Sobe = { -0.6, -0.3, 0 } } },
	} },
	invocar = { dur = 1.12, entra = 0.08, sai = 0.32, q = {
		{ t = 0.2, j = { RightShoulder = { 40, 0, -46 }, RightElbow = { 116, 0, 0 }, LeftShoulder = { 40, 0, 46 }, LeftElbow = { 116, 0, 0 }, Waist = { -32, 0, 0 }, Neck = { -14, 0, 0 }, RightHip = { 50, 0, 8 }, LeftHip = { 50, 0, -8 }, RightKnee = { -78, 0, 0 }, LeftKnee = { -78, 0, 0 }, Sobe = { -0.75, 0, 0 } } },
		{ t = 0.44, j = { RightShoulder = { 44, 0, -50 }, RightElbow = { 124, 0, 0 }, LeftShoulder = { 44, 0, 50 }, LeftElbow = { 124, 0, 0 }, Waist = { -37, 0, 0 }, Neck = { -18, 0, 0 }, RightHip = { 56, 0, 8 }, LeftHip = { 56, 0, -8 }, RightKnee = { -86, 0, 0 }, LeftKnee = { -86, 0, 0 }, Sobe = { -0.88, 0, 0 } } },
		{ t = 0.56, e = "rapido", j = { RightShoulder = { 158, 0, 40 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { 158, 0, -40 }, LeftElbow = { 10, 0, 0 }, Waist = { 22, 0, 0 }, Neck = { 28, 0, 0 }, Root = { 4, 0, 0 }, RightHip = { -6, 0, 12 }, LeftHip = { 14, 0, -12 }, LeftKnee = { -20, 0, 0 }, Sobe = { 0.25, 0, 0 } } },
		{ t = 0.82, j = { RightShoulder = { 166, 0, 46 }, RightElbow = { 6, 0, 0 }, LeftShoulder = { 166, 0, -46 }, LeftElbow = { 6, 0, 0 }, Waist = { 25, 0, 0 }, Neck = { 31, 0, 0 }, Root = { 4, 0, 0 }, RightHip = { -6, 0, 12 }, LeftHip = { 15, 0, -12 }, LeftKnee = { -22, 0, 0 }, Sobe = { 0.3, 0, 0 } } },
	} },
	avanco = { dur = 0.66, entra = 0.04, sai = 0.16, q = {
		{ t = 0.18, j = { RightShoulder = { -40, 0, 30 }, RightElbow = { 70, 0, 0 }, LeftShoulder = { 70, 0, -10 }, LeftElbow = { 70, 0, 0 }, Waist = { -40, -24, 0 }, Neck = { 28, 18, 0 }, RightHip = { 78, 0, 0 }, LeftHip = { -14, 0, 0 }, RightKnee = { -104, 0, 0 }, LeftKnee = { -54, 0, 0 }, Sobe = { -0.85, 0.3, 0 } } },
		{ t = 0.28, e = "rapido", j = { RightShoulder = { -24, 0, 24 }, RightElbow = { 12, 0, 0 }, LeftShoulder = { -20, 0, -24 }, LeftElbow = { 14, 0, 0 }, Waist = { -46, 0, 0 }, Neck = { 48, 0, 0 }, Root = { -26, 0, 0 }, RightHip = { 34, 0, 0 }, LeftHip = { -46, 0, 0 }, RightKnee = { -30, 0, 0 }, LeftKnee = { -24, 0, 0 }, Sobe = { -0.4, -0.5, 0 } } },
		{ t = 0.5, j = { RightShoulder = { -28, 0, 26 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { -24, 0, -26 }, LeftElbow = { 12, 0, 0 }, Waist = { -48, 0, 0 }, Neck = { 50, 0, 0 }, Root = { -28, 0, 0 }, RightHip = { 30, 0, 0 }, LeftHip = { -50, 0, 0 }, RightKnee = { -26, 0, 0 }, LeftKnee = { -28, 0, 0 }, Sobe = { -0.42, -0.5, 0 } } },
	} },
	concentrar = { dur = 0.92, entra = 0.08, sai = 0.3, q = {
		{ t = 0.2, j = { RightShoulder = { 66, 0, -52 }, RightElbow = { 96, 0, 0 }, LeftShoulder = { 66, 0, 52 }, LeftElbow = { 96, 0, 0 }, Waist = { -22, 0, 0 }, Neck = { -20, 0, 0 }, RightHip = { 34, 0, 8 }, LeftHip = { 34, 0, -8 }, RightKnee = { -56, 0, 0 }, LeftKnee = { -56, 0, 0 }, Sobe = { -0.45, 0, 0 } } },
		{ t = 0.32, e = "rapido", j = { RightShoulder = { 18, 0, 62 }, RightElbow = { 52, 0, 0 }, LeftShoulder = { 18, 0, -62 }, LeftElbow = { 52, 0, 0 }, Waist = { 20, 0, 0 }, Neck = { 26, 0, 0 }, RightHip = { 4, 0, 16 }, LeftHip = { 4, 0, -16 }, RightKnee = { -14, 0, 0 }, LeftKnee = { -14, 0, 0 }, Sobe = { -0.12, 0, 0 } } },
		{ t = 0.62, j = { RightShoulder = { 14, 0, 68 }, RightElbow = { 58, 0, 0 }, LeftShoulder = { 14, 0, -68 }, LeftElbow = { 58, 0, 0 }, Waist = { 23, 0, 0 }, Neck = { 29, 0, 0 }, RightHip = { 4, 0, 16 }, LeftHip = { 4, 0, -16 }, RightKnee = { -14, 0, 0 }, LeftKnee = { -14, 0, 0 }, Sobe = { -0.1, 0, 0 } } },
	} },
	ult = { dur = 1.7, entra = 0.1, sai = 0.4, q = {
		{ t = 0.3, j = { RightShoulder = { 56, 0, -48 }, RightElbow = { 118, 0, 0 }, LeftShoulder = { 56, 0, 48 }, LeftElbow = { 118, 0, 0 }, Waist = { -46, 0, 0 }, Neck = { -26, 0, 0 }, Root = { -6, 0, 0 }, RightHip = { 78, 0, 8 }, LeftHip = { 78, 0, -8 }, RightKnee = { -112, 0, 0 }, LeftKnee = { -112, 0, 0 }, Sobe = { -1.2, 0, 0 } } },
		{ t = 0.64, j = { RightShoulder = { 60, 0, -54 }, RightElbow = { 128, 0, 0 }, LeftShoulder = { 60, 0, 54 }, LeftElbow = { 128, 0, 0 }, Waist = { -52, 0, 0 }, Neck = { -30, 0, 0 }, Root = { -6, 0, 0 }, RightHip = { 82, 0, 8 }, LeftHip = { 82, 0, -8 }, RightKnee = { -118, 0, 0 }, LeftKnee = { -118, 0, 0 }, Sobe = { -1.3, 0, 0 } } },
		{ t = 0.78, e = "rapido", j = { RightShoulder = { 46, 0, 128 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 46, 0, -128 }, LeftElbow = { 4, 0, 0 }, Waist = { 36, 0, 0 }, Neck = { 38, 0, 0 }, Root = { 10, 0, 0 }, RightHip = { -14, 0, 16 }, LeftHip = { 38, 0, -16 }, LeftKnee = { -58, 0, 0 }, Sobe = { 1.3, 0, 0 } } },
		{ t = 1.25, j = { RightShoulder = { 40, 0, 136 }, RightElbow = { 6, 0, 0 }, LeftShoulder = { 40, 0, -136 }, LeftElbow = { 6, 0, 0 }, Waist = { 40, 0, 0 }, Neck = { 42, 0, 0 }, Root = { 11, 0, 0 }, RightHip = { -14, 0, 16 }, LeftHip = { 40, 0, -16 }, LeftKnee = { -62, 0, 0 }, Sobe = { 1.5, 0, 0 } } },
	} },
	esquiva = { dur = 0.5, entra = 0.03, sai = 0.1, q = {
		{ t = 0.06, j = { Root = { -30, 0, 0 }, Waist = { -40, 0, 0 }, Neck = { -30, 0, 0 }, RightShoulder = { 70, 0, -10 }, LeftShoulder = { 70, 0, 10 }, RightElbow = { 70, 0, 0 }, LeftElbow = { 70, 0, 0 }, RightHip = { 100, 0, 0 }, LeftHip = { 100, 0, 0 }, RightKnee = { -120, 0, 0 }, LeftKnee = { -120, 0, 0 }, Sobe = { -0.9, 0, 0 } } },
		{ t = 0.38, j = { Root = { -350, 0, 0 }, Waist = { -44, 0, 0 }, Neck = { -30, 0, 0 }, RightShoulder = { 74, 0, -10 }, LeftShoulder = { 74, 0, 10 }, RightElbow = { 80, 0, 0 }, LeftElbow = { 80, 0, 0 }, RightHip = { 104, 0, 0 }, LeftHip = { 96, 0, 0 }, RightKnee = { -122, 0, 0 }, LeftKnee = { -112, 0, 0 }, Sobe = { -0.9, 0, 0 } } },
		{ t = 0.44, j = { Root = { -360, 0, 0 }, Waist = { -20, 0, 0 }, Neck = { 8, 0, 0 }, RightShoulder = { 20, 0, 12 }, LeftShoulder = { 20, 0, -12 }, RightElbow = { 24, 0, 0 }, LeftElbow = { 24, 0, 0 }, RightHip = { 40, 0, 0 }, LeftHip = { 10, 0, 0 }, RightKnee = { -46, 0, 0 }, LeftKnee = { -30, 0, 0 }, Sobe = { -0.35, 0, 0 } } },
	} },
	pocao = { dur = 0.9, entra = 0.12, sai = 0.2, q = {
		{ t = 0.25, j = { LeftShoulder = { 108, 0, 22 }, LeftElbow = { 112, 0, 0 }, Neck = { 24, 0, 0 }, Waist = { 10, 0, 0 } } },
		{ t = 0.65, j = { LeftShoulder = { 122, 0, 24 }, LeftElbow = { 118, 0, 0 }, Neck = { 34, 0, 0 }, Waist = { 14, 0, 0 } } },
	} },
	vitoria = { dur = 1.4, entra = 0.12, sai = 0.35, q = {
		{ t = 0.22, j = { RightShoulder = { 30, 0, 10 }, RightElbow = { 100, 0, 0 }, LeftShoulder = { 20, 0, -14 }, LeftElbow = { 70, 0, 0 }, Waist = { -18, 0, 0 }, RightHip = { 30, 0, 4 }, LeftHip = { 30, 0, -4 }, RightKnee = { -50, 0, 0 }, LeftKnee = { -50, 0, 0 }, Sobe = { -0.4, 0, 0 } } },
		{ t = 0.42, e = "rapido", j = { RightShoulder = { 178, 0, 12 }, LeftShoulder = { 0, 0, -46 }, LeftElbow = { 60, 0, 0 }, Waist = { 14, -10, 0 }, Neck = { 20, 0, 0 }, RightHip = { 0, 0, 8 }, LeftHip = { 8, 0, -8 } } },
		{ t = 1.05, j = { RightShoulder = { 184, 0, 12 }, LeftShoulder = { 0, 0, -48 }, LeftElbow = { 64, 0, 0 }, Waist = { 16, -10, 0 }, Neck = { 24, 0, 0 }, RightHip = { 0, 0, 8 }, LeftHip = { 8, 0, -8 } } },
	} },
}
Personagem.CLIPES = CLIPES

type Corpo = {
	juntas: { [string]: any }, clipe: Clipe?, de: { [string]: { number } }?, nome: string, t0: number, bate: number, pausa: number, raca: string, rank: number, arma: string, extras: { Instance },
	asas: { { w: Weld, c0: CFrame, s: number } }, cauda: { { w: Weld, c0: CFrame } }, pegada: Weld?, rastro: Trail?, rotulo: TextLabel?, nivel: number, modelo: Model,
}
local corpos: { [Player]: Corpo } = {}

function Personagem.amostrar(c: Clipe, t: number): { [string]: { number } }
	local q = c.q
	local a, b = q[1], q[1]
	for i = 2, #q do
		if t >= q[i - 1].t then a, b = q[i - 1], q[i] end
	end
	if t >= q[#q].t then a = q[#q]; b = a end
	local k = if a == b then 0 else math.clamp((t - a.t) / (b.t - a.t), 0, 1)
	k = if b.e == "rapido" then 1 - (1 - k) ^ 3 else k * k * (3 - 2 * k)
	local fora: { [string]: { number } } = {}
	for nome, v in a.j do
		local w = b.j[nome] or { 0, 0, 0 }
		fora[nome] = { v[1] + (w[1] - v[1]) * k, v[2] + (w[2] - v[2]) * k, v[3] + (w[3] - v[3]) * k }
	end
	for nome, w in b.j do
		if not a.j[nome] then fora[nome] = { w[1] * k, w[2] * k, w[3] * k } end
	end
	return fora
end

function Personagem.tocar(j: Player, nome: string)
	local c = corpos[j]
	local clipe = CLIPES[nome]
	if not c or not clipe then return end
	-- emenda um golpe no outro sem voltar à pose parada
	local velho = c.clipe
	c.de = if velho then Personagem.amostrar(velho, os.clock() - c.t0) else nil
	c.clipe, c.nome, c.t0 = clipe, nome, os.clock()
	local r = c.rastro
	if r and nome ~= "pocao" and nome ~= "esquiva" and nome ~= "vitoria" and nome ~= "concentrar" then
		r.Enabled = true
		task.delay(clipe.dur * 0.75, function()
			if os.clock() - c.t0 >= clipe.dur * 0.7 then r.Enabled = false end
		end)
	end
end

-- quadro de impacto: a pose congela por um instante quando o golpe acerta
function Personagem.pausar(j: Player, t: number)
	local c = corpos[j]
	if c and c.clipe then c.pausa = math.max(c.pausa, t) end
end

---------------------------------------------------------------- aparência
local function presa(c: Corpo, em: string, tam: Vector3, c0: CFrame, cor: Color3, mat: Enum.Material, forma: string?): (Part?, Weld?)
	local base = c.modelo:FindFirstChild(em)
	if not base or not base:IsA("BasePart") then return nil, nil end
	local p = Instance.new("Part")
	p.Size = tam
	p.Color = cor
	p.Material = mat
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	if forma == "esfera" then
		local me = Instance.new("SpecialMesh")
		me.MeshType = Enum.MeshType.Sphere
		me.Parent = p
	elseif forma == "cunha" then
		local me = Instance.new("SpecialMesh")
		me.MeshType = Enum.MeshType.Wedge
		me.Parent = p
	end
	local w = Instance.new("Weld")
	w.Part0 = base
	w.Part1 = p
	w.C0 = c0
	w.Parent = p
	p.CFrame = base.CFrame * c0
	p.Parent = Efeitos.pasta
	table.insert(c.extras, p)
	return p, w
end
local function ang(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

local function aura(c: Corpo, cor: Color3, cor2: Color3, taxa: number, tex: string)
	local raiz = c.modelo:FindFirstChild("HumanoidRootPart")
	if not raiz then return end
	local e = Instance.new("ParticleEmitter")
	e.Texture = Efeitos.TEX[tex]
	e.Color = ColorSequence.new(cor, cor2)
	e.LightEmission = 0.8
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.7), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new(0.35, 1)
	e.Lifetime = NumberRange.new(0.7, 1.3)
	e.Speed = NumberRange.new(1, 3)
	e.Acceleration = V3(0, 4, 0)
	e.Rate = taxa
	e.Shape = Enum.ParticleEmitterShape.Cylinder
	e.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	e.Parent = raiz
	local l = Instance.new("PointLight")
	l.Color = cor
	l.Range = 12
	l.Brightness = 1
	l.Parent = raiz
	table.insert(c.extras, e)
	table.insert(c.extras, l)
end

local function chifres(c: Corpo, cor: Color3, t: number)
	for s = -1, 1, 2 do
		presa(c, "Head", V3(0.24, 0.8, 0.24) * t, CFrame.new(s * 0.42, 0.6, -0.1) * ang(-18, 0, -s * 24), cor, M.Slate)
		presa(c, "Head", V3(0.16, 0.6, 0.16) * t, CFrame.new(s * 0.62, 0.6 + 0.6 * t, -0.05) * ang(16, 0, s * 12), cor:Lerp(Color3.new(1, 1, 1), 0.3), M.Slate)
	end
end
local function asas(c: Corpo, cor: Color3, cor2: Color3, plumas: number, neon: boolean)
	for s = -1, 1, 2 do
		for i = 1, plumas do
			local a = -8 + (i - 1) * (78 / plumas)
			local comp = 4.6 - i * 0.42
			local c0 = CFrame.new(s * 0.35, 0.55, 0.55) * ang(0, -s * 24, s * (52 - a)) * CFrame.new(s * comp * 0.5, 0, 0)
			local _, w = presa(c, "UpperTorso", V3(comp, 0.62, 0.1), c0, cor:Lerp(cor2, i / plumas), if neon then M.Neon else M.Fabric)
			if w then table.insert(c.asas, { w = w, c0 = c0, s = s }) end
		end
	end
end
local function cauda(c: Corpo, cor: Color3, mat: Enum.Material, n: number)
	for i = 1, n do
		local c0 = CFrame.new(0, -0.2 - i * 0.22, 0.4 + i * 0.5) * ang(-24, 0, 0)
		local _, w = presa(c, "LowerTorso", V3(0.48 - i * 0.06, 0.48 - i * 0.06, 0.72), c0, cor, mat)
		if w then table.insert(c.cauda, { w = w, c0 = c0 }) end
	end
end
local function orelhas(c: Corpo, cor: Color3, comp: number, sobe: number)
	for s = -1, 1, 2 do presa(c, "Head", V3(comp, 0.32, 0.14), CFrame.new(s * (0.55 + comp * 0.4), 0.12 + sobe, 0.05) * ang(0, s * 22, s * (18 + sobe * 60)), cor, M.SmoothPlastic, "esfera") end
end

local VISUAL: { [string]: (Corpo, Config.Raca) -> () } = {
	goblin = function(c, r) orelhas(c, r.cor, 1.15, 0); presa(c, "Head", V3(0.26, 0.24, 0.6), CFrame.new(0, 0, -0.75), r.cor, M.SmoothPlastic, "esfera") end,
	humano = function(c, r) presa(c, "UpperTorso", V3(1.6, 2.6, 0.1), CFrame.new(0, -0.5, 0.62) * ang(8, 0, 0), r.cor2, M.Fabric) end,
	elfo = function(c, r) orelhas(c, rgb(240, 205, 175), 0.95, 0.12); aura(c, r.cor, r.cor2, 5, "brilho") end,
	anao = function(c, r)
		presa(c, "Head", V3(0.95, 0.95, 0.5), CFrame.new(0, -0.5, -0.45), r.cor, M.Fabric, "esfera")
		for s = -1, 1, 2 do presa(c, "UpperTorso", V3(0.95, 0.5, 1.2), CFrame.new(s * 1.05, 0.75, 0) * ang(0, 0, -s * 14), rgb(150, 150, 162), M.Metal) end
	end,
	orc = function(c, r)
		for s = -1, 1, 2 do
			presa(c, "Head", V3(0.16, 0.46, 0.16), CFrame.new(s * 0.27, -0.25, -0.6) * ang(-12, 0, 0), rgb(245, 240, 220), M.SmoothPlastic)
			presa(c, "UpperTorso", V3(0.9, 0.5, 1.15), CFrame.new(s * 1.05, 0.75, 0) * ang(0, 0, -s * 14), r.cor2, M.Leather)
			presa(c, "UpperTorso", V3(0.2, 0.7, 0.2), CFrame.new(s * 1.2, 1.15, 0) * ang(0, 0, -s * 24), rgb(245, 240, 220), M.SmoothPlastic)
		end
	end,
	vampiro = function(c, r)
		presa(c, "UpperTorso", V3(2.1, 3.4, 0.1), CFrame.new(0, -0.8, 0.66) * ang(10, 0, 0), r.cor2, M.Fabric)
		for s = -1, 1, 2 do presa(c, "UpperTorso", V3(0.75, 1, 0.12), CFrame.new(s * 0.55, 1.15, 0.45) * ang(-8, s * 28, -s * 14), r.cor, M.Fabric) end
		aura(c, r.cor, r.cor2, 8, "fumaca")
	end,
	lobisomem = function(c, r)
		for s = -1, 1, 2 do presa(c, "Head", V3(0.2, 0.7, 0.5), CFrame.new(s * 0.42, 0.75, 0) * ang(0, 90, 0), r.cor, M.Fabric, "cunha") end
		presa(c, "UpperTorso", V3(2.2, 0.9, 1.5), CFrame.new(0, 0.72, 0.05), r.cor, M.Fabric, "esfera")
		cauda(c, r.cor, M.Fabric, 4)
		aura(c, r.cor2, r.cor, 6, "brilho")
	end,
	demonio = function(c, r) chifres(c, rgb(44, 26, 30), 1.2); asas(c, r.cor2, r.cor, 4, false); cauda(c, r.cor2, M.Slate, 5); aura(c, r.cor, r.cor2, 16, "fogo") end,
	dragao = function(c, r) chifres(c, r.cor2, 1.4); asas(c, r.cor, r.cor2, 5, false); cauda(c, r.cor2, M.Slate, 6); aura(c, r.cor, r.cor2, 20, "fogo") end,
	celestial = function(c, r)
		asas(c, rgb(255, 255, 255), r.cor, 6, true)
		for i = 0, 11 do
			local a = i / 12 * 360
			presa(c, "Head", V3(0.46, 0.12, 0.12), CFrame.new(0, 1.15, 0) * ang(0, a, 0) * CFrame.new(0, 0, 0.85), r.cor, M.Neon)
		end
		aura(c, r.cor, r.cor2, 24, "brilho")
	end,
}

local PEGA_SOLTA = CFrame.new(0, -0.15, 0) * ang(98, 0, 0) -- lâmina para a frente ao andar
local PEGA_GOLPE = CFrame.new(0, -0.15, 0) * ang(6, 0, 0) -- lâmina alinhada ao braço ao bater

local function arma(c: Corpo, a: Config.Arma)
	local escuro = rgb(52, 40, 38)
	local cabo, w = presa(c, "RightHand", V3(0.26, 1.1, 0.26), PEGA_SOLTA, escuro, M.Leather)
	if not cabo or not w then return end
	c.pegada = w
	local function parte(tam: Vector3, cf: CFrame, cor: Color3, mat: Enum.Material, ponta: boolean?): Part
		local p = Instance.new("Part")
		p.Size = tam
		p.Color = cor
		p.Material = mat
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CFrame = cabo.CFrame * cf
		if ponta then
			local me = Instance.new("SpecialMesh")
			me.MeshType = Enum.MeshType.Wedge
			me.Parent = p
		end
		local s = Instance.new("Weld")
		s.Part0 = cabo
		s.Part1 = p
		s.C0 = cf
		s.Parent = p
		p.Parent = cabo
		return p
	end
	local tam = a.tam
	parte(V3(0.3, 0.26, 1.25), CFrame.new(0, -0.6, 0), a.cor:Lerp(Color3.new(), 0.35), M.Metal)
	parte(V3(0.36, 0.36, 0.36), CFrame.new(0, 0.62, 0) * ang(45, 45, 0), a.cor, if a.neon then M.Neon else M.Metal)
	local lam = parte(V3(0.14, tam, 0.62), CFrame.new(0, -0.7 - tam / 2, 0), if a.neon then a.cor:Lerp(rgb(40, 40, 52), 0.55) else a.cor, M.Metal)
	parte(V3(0.14, 0.62, 0.62), CFrame.new(0, -1 - tam, 0) * ang(180, 0, 0), if a.neon then a.cor else a.cor:Lerp(Color3.new(1, 1, 1), 0.2), M.Metal, true)
	if a.neon then
		parte(V3(0.18, tam * 0.92, 0.2), CFrame.new(0, -0.7 - tam / 2, 0), a.cor, M.Neon)
		local l = Instance.new("PointLight")
		l.Color = a.cor
		l.Range = 9
		l.Brightness = 1.6
		l.Parent = lam
	end
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position = V3(0, tam * 0.35, 0), V3(0, -tam * 0.6, 0)
	a0.Parent, a1.Parent = lam, lam
	local t = Instance.new("Trail")
	t.Attachment0, t.Attachment1 = a0, a1
	t.Color = ColorSequence.new(a.cor:Lerp(Color3.new(1, 1, 1), 0.6), a.cor)
	t.Transparency = NumberSequence.new(0.15, 1)
	t.LightEmission = 0.9
	t.Lifetime = 0.16
	t.Enabled = false
	t.Parent = lam
	c.rastro = t
end

local function placa(c: Corpo, j: Player)
	local cab = c.modelo:FindFirstChild("Head")
	if not cab or not cab:IsA("BasePart") then return end
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromOffset(190, 42)
	g.StudsOffset = V3(0, 2.9, 0)
	g.MaxDistance = 90
	g.Adornee = cab
	g.Enabled = j ~= Players.LocalPlayer
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 15
	l.RichText = true
	l.TextStrokeTransparency = 0.4
	l.TextColor3 = Color3.new(1, 1, 1)
	l.Parent = g
	g.Parent = cab
	table.insert(c.extras, g)
	c.rotulo = l
end

local function vestir(j: Player, c: Corpo)
	for _, x in c.extras do x:Destroy() end
	table.clear(c.extras)
	table.clear(c.asas)
	table.clear(c.cauda)
	c.pegada, c.rastro, c.rotulo = nil, nil, nil
	local r = Config.RacaPorId[c.raca]
	if r then
		VISUAL[r.id](c, r)
		if c.rank > 0 then aura(c, r.cor, Color3.new(1, 1, 1), c.rank * 5, "brilho") end
	end
	local a = Config.ArmaPorId[c.arma]
	if a then arma(c, a) end
	placa(c, j)
	if c.rotulo then
		local hex = if r then r.cor:Lerp(Color3.new(1, 1, 1), 0.25):ToHex() else "FFFFFF"
		c.rotulo.Text = `{j.DisplayName}\n<font color="#{hex}">{if r then r.nome else ""} {string.rep("★", c.rank)}  Nv {c.nivel}</font>`
	end
end

local function juntas(m: Model): { [string]: any }
	local t = {}
	for _, d in m:GetDescendants() do
		if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then t[d.Name] = d end
	end
	return t
end

local function cuidar(j: Player, dt: number)
	local m = j.Character
	local c = corpos[j]
	if not m or not m.Parent then
		if c then
			for _, x in c.extras do x:Destroy() end
			corpos[j] = nil
		end
		return
	end
	if c and c.modelo == m and not (m:FindFirstChild("RightHand") and m:FindFirstChild("Head")) then
		for _, x in c.extras do x:Destroy() end -- corpo saiu da memória do celular
		corpos[j] = nil
		return
	end
	if not c or c.modelo ~= m then
		if not m:FindFirstChild("RightHand") or not m:FindFirstChild("Head") or not m:FindFirstChild("UpperTorso") then return end
		if c then for _, x in c.extras do x:Destroy() end end
		local novo: Corpo = { juntas = juntas(m), clipe = nil, de = nil, nome = "", t0 = 0, bate = 0, pausa = 0, raca = "?", rank = -1, arma = "", extras = {}, asas = {}, cauda = {}, pegada = nil, rastro = nil, rotulo = nil, nivel = 0, modelo = m }
		c = novo
		corpos[j] = novo
	end
	if not c then return end
	local raca, rank, arm, nivel = j:GetAttribute("Raca") or "", j:GetAttribute("Rank") or 0, j:GetAttribute("Arma") or "madeira", j:GetAttribute("Nivel") or 1
	if raca ~= c.raca or rank ~= c.rank or arm ~= c.arma or nivel ~= c.nivel then
		c.raca, c.rank, c.arma, c.nivel = raca :: string, rank :: number, arm :: string, nivel :: number
		vestir(j, c)
	end
	local agora = os.clock()
	if c.pausa > 0 then
		c.pausa -= dt
		c.t0 += dt
	end
	local clipe, peso = c.clipe, 0
	if clipe then
		local t = agora - c.t0
		if t >= clipe.dur then
			c.clipe = nil
		else
			peso = math.clamp(math.min(t / clipe.entra, (clipe.dur - t) / clipe.sai), 0, 1)
			local de = if t < clipe.entra * 1.5 then c.de else nil
			if de then peso = 1 end
			local pose = Personagem.amostrar(clipe, t)
			-- juntas que só o golpe anterior usava voltam aos poucos
			for nome, o in de or {} do
				local jt = c.juntas[nome]
				if jt and jt.Parent and not pose[nome] then
					jt.Transform = CFrame.Angles(math.rad(o[1]), math.rad(o[2]), math.rad(o[3])):Lerp(jt.Transform, t / (clipe.entra * 1.5))
				end
			end
			local sobe = pose.Sobe or { 0, 0, 0 }
			if not pose.Root then pose.Root = { 0, 0, 0 } end
			for nome, v in pose do
				local o = de and de[nome]
				if o and nome == "Sobe" then
					-- deslocamento não é ângulo
				elseif o then
					local k = t / (clipe.entra * 1.5)
					v = { o[1] % 360 + ((v[1] - o[1] % 360 + 180) % 360 - 180) * k, o[2] % 360 + ((v[2] - o[2] % 360 + 180) % 360 - 180) * k, o[3] + (v[3] - o[3]) * k }
				end
				local jt = c.juntas[nome]
				if jt and jt.Parent then
					local alvo = CFrame.Angles(math.rad(v[1]), math.rad(v[2]), math.rad(v[3]))
					if nome == "Root" then alvo = CFrame.new(0, sobe[1], sobe[2]) * alvo end
					jt.Transform = if peso >= 1 then alvo else jt.Transform:Lerp(alvo, peso)
				end
			end
		end
	end
	local pega = c.pegada
	if pega then
		local bate = if c.nome == "pocao" or c.nome == "esquiva" then 0 else peso
		pega.C0 = pega.C0:Lerp(PEGA_SOLTA:Lerp(PEGA_GOLPE, bate), 1 - math.exp(-30 * dt))
	end
	local h = m:FindFirstChildOfClass("Humanoid")
	local mov = if h then h.MoveDirection.Magnitude else 0
	c.bate += dt * (2 + mov * 3.4)
	local bat = math.sin(c.bate) * (9 + mov * 9) + mov * 12
	for _, a in c.asas do a.w.C0 = CFrame.new(a.s * 0.35, 0.55, 0.55) * CFrame.Angles(0, math.rad(a.s * bat), 0) * CFrame.new(-a.s * 0.35, -0.55, -0.55) * a.c0 end
	for i, k in c.cauda do k.w.C0 = CFrame.new(math.sin(agora * 3 - i * 0.6) * 0.09 * i, math.sin(agora * 2 - i * 0.5) * 0.04 * i, 0) * k.c0 end
end

function Personagem.iniciar()
	-- depois das animações padrão do Roblox e antes da física
	RunService.PreSimulation:Connect(function(dt)
		for _, j in Players:GetPlayers() do cuidar(j, dt) end
	end)
	Players.PlayerRemoving:Connect(function(j)
		local c = corpos[j]
		if c then for _, x in c.extras do x:Destroy() end end
		corpos[j] = nil
	end)
end

return Personagem
