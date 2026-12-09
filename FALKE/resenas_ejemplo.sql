-- Datos de ejemplo (parodia) para "Tu reseña" y el carrusel de la página de inicio.
-- 1) Crea 9 empresas ficticias (videojuegos, música, software y publicidad) si no existen.
-- 2) Crea 9 usuarios ficticios (mail: inicial del nombre + inicial del apellido + @mailfalso.com, contraseña 123) si no existen.
-- 3) Borra TODAS las reseñas actuales y carga 9 reseñas (promedio 4,61). La 9 queda oculta de la landing pero cuenta para el promedio.
-- No toca los usuarios ni las empresas que ya tenías. Las filas nuevas se cargan sin DVH: después recalcular desde Integridad.
-- Se puede ejecutar más de una vez.
USE FalkeDB;
GO
SET NOCOUNT ON;
GO

-- La tabla de reseñas se creó con una columna de rol que ya no se usa: se la saca si todavía existe.
IF COL_LENGTH(N'dbo.ResenaTable', N'mostrar_rol_resena') IS NOT NULL
    ALTER TABLE dbo.ResenaTable DROP COLUMN mostrar_rol_resena;
GO

DELETE FROM dbo.ResenaTable;
GO

-- Empresas ficticias
DECLARE @e TABLE (nombre nvarchar(100), contacto nvarchar(30), plan_s varchar(20), fecha_alta datetime, cuit nvarchar(20),
                  rubro nvarchar(100), domicilio nvarchar(200), facturacion varchar(20), renovacion datetime);
INSERT INTO @e (nombre, contacto, plan_s, fecha_alta, cuit, rubro, domicilio, facturacion, renovacion) VALUES
(N'Idd Software', N'+54 11 5555 0101', 'apex', '2026-08-10', N'30-71234501-9', N'Videojuegos', N'Av. Corrientes 1540, Buenos Aires', 'anual', '2027-08-10'),
(N'Epik Games', N'+54 11 5555 0102', 'apex', '2026-08-24', N'30-71234512-4', N'Videojuegos', N'Av. del Libertador 2200, Buenos Aires', 'anual', '2027-08-24'),
(N'Válvula Software', N'+54 11 5555 0103', 'hunter', '2026-09-05', N'30-71234536-1', N'Videojuegos', N'Av. Cabildo 3100, Buenos Aires', 'mensual', '2027-01-05'),
(N'Möbius Digitel Games', N'+54 11 5555 0104', 'hunter', '2026-09-20', N'30-71234524-8', N'Videojuegos', N'Defensa 745, Buenos Aires', 'mensual', '2027-01-20'),
(N'Sub Pup Records', N'+54 11 5555 0105', 'scout', '2026-10-02', N'30-71234549-3', N'Música', N'Gurruchaga 1650, Buenos Aires', 'mensual', '2027-01-02'),
(N'Adobo Systems', N'+54 351 555 0106', 'apex', '2026-10-15', N'30-71234563-9', N'Software', N'Av. Rafael Núñez 4310, Córdoba', 'anual', '2027-10-15'),
(N'JetBrinks', N'+54 351 555 0107', 'hunter', '2026-10-28', N'30-71234587-6', N'Software', N'Obispo Trejo 340, Córdoba', 'anual', '2027-10-28'),
(N'BBDD Worldwide', N'+54 11 5555 0108', 'apex', '2026-11-06', N'30-71234601-5', N'Publicidad', N'Av. Santa Fe 2480, Buenos Aires', 'anual', '2027-11-06'),
(N'Dogra5', N'+54 11 5555 0109', 'scout', '2026-11-18', N'30-71234615-5', N'Publicidad', N'Thames 1822, Buenos Aires', 'mensual', '2027-01-18');

INSERT INTO dbo.EmpresaClienteTable (nombre_empresa, num_contacto_empresa, plan_suscripcion_empresa, fecha_alta_empresa, estado_empresa,
                                     cuit_empresa, rubro_empresa, domicilio_empresa, facturacion_empresa, fecha_renovacion_empresa)
SELECT e.nombre, e.contacto, e.plan_s, e.fecha_alta, 'activa', e.cuit, e.rubro, e.domicilio, e.facturacion, e.renovacion
FROM @e e
WHERE NOT EXISTS (SELECT 1 FROM dbo.EmpresaClienteTable x WHERE x.nombre_empresa = e.nombre);
GO

-- Usuarios ficticios (contraseña 123, hash SHA-256)
DECLARE @u TABLE (nombre nvarchar(100), apellido nvarchar(100), email nvarchar(150), empresa nvarchar(100), rol nvarchar(50));
INSERT INTO @u (nombre, apellido, email, empresa, rol) VALUES
(N'Jon', N'Carmuck', 'jc@mailfalso.com', N'Idd Software', 'Administrador'),
(N'Tim', N'Sweeny', 'ts@mailfalso.com', N'Epik Games', 'Administrador'),
(N'Gabe', N'Nuwell', 'gn@mailfalso.com', N'Válvula Software', 'Administrador'),
(N'Alex', N'Beachball', 'ab@mailfalso.com', N'Möbius Digitel Games', 'Administrador'),
(N'Jonathan', N'Ponyman', 'jp@mailfalso.com', N'Sub Pup Records', 'Administrador'),
(N'Shantanu', N'Narayan', 'sn@mailfalso.com', N'Adobo Systems', 'Administrador'),
(N'Maxim', N'Shafirof', 'ms@mailfalso.com', N'JetBrinks', 'Administrador'),
(N'Andrew', N'Robertsen', 'ar@mailfalso.com', N'BBDD Worldwide', 'Administrador'),
(N'David', N'Dogra', 'dd@mailfalso.com', N'Dogra5', 'Administrador');

INSERT INTO dbo.UsuarioTable (id_empresa, nombre_usuario, apellido_usuario, email_usuario, contrasena_hash_usuario,
                              rol_permiso, estado_usuario, intentos_fallidos_usuario, id_idioma)
SELECT emp.id_empresa, u.nombre, u.apellido, u.email,
       'a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3',
       u.rol, 1, 0, 1
FROM @u u
JOIN dbo.EmpresaClienteTable emp ON emp.nombre_empresa = u.empresa
WHERE NOT EXISTS (SELECT 1 FROM dbo.UsuarioTable x WHERE x.email_usuario = u.email);
GO

-- Reseñas
DECLARE @r TABLE (email nvarchar(150), puntaje decimal(2, 1), texto nvarchar(500), dias_atras int,
                  mostrar_nombre bit, mostrar_empresa bit, mostrar_inicio bit);
INSERT INTO @r (email, puntaje, texto, dias_atras, mostrar_nombre, mostrar_empresa, mostrar_inicio) VALUES
('jc@mailfalso.com', 3.5, N'Hay una buena idea acá, pero no me alcanza. Las mediciones no documentan la latencia entre el sensor y el cuadro registrado, no puedo reproducir una sesión de forma exacta y el informe resume sin dejarme ver los datos crudos. Una herramienta de medición vale lo que vale su precisión: resuelvan eso y subo la nota. La interfaz, en cambio, está prolija.', 30, 1, 1, 1),
('ts@mailfalso.com', 5.0, N'Para un equipo de cualquier tamaño, probar un juego con jugadores reales tiene que ser accesible, y acá lo es. Armamos el análisis de varias sesiones en una tarde y el informe se lo pasamos directo al equipo de diseño. Muy buena herramienta para toda la industria.', 26, 1, 1, 1),
('gn@mailfalso.com', 4.5, N'En casa decidimos con datos de jugadores de verdad, no con opiniones. Poder ver la mirada de muchas sesiones juntas en un solo informe nos ahorra discusiones largas. Lo mejor es que se arranca sin pedir permiso a nadie. Le faltaría una forma de automatizarlo.', 22, 1, 1, 1),
('ab@mailfalso.com', 4.0, N'Probamos con Falke el primer tramo de nuestro juego de exploración espacial. El mapa de calor mostró que los jugadores miraban hasta el último planeta menos la nave, así que la hicimos más visible. Los informes son claros, aunque al principio costó interpretar las fijaciones.', 18, 1, 1, 1),
('jp@mailfalso.com', 5.0, N'Nuestro sello trabaja con bandas que no tienen presupuesto para investigaciones. Ver qué mira un fan en la página de una banda antes de decidir qué destacar fue muy revelador. Lo bueno es que es simple y se entiende sin ser especialista.', 14, 1, 1, 1),
('sn@mailfalso.com', 5.0, N'Muy útil para validar flujos de la aplicación antes de pasarlos a desarrollo. El análisis múltiple ordena los hallazgos en un solo informe y se puede compartir con todo el equipo. Sumaría más formatos de exportación, pero el resultado es excelente.', 11, 1, 1, 1),
('ms@mailfalso.com', 4.5, N'Soy desarrollador y valoro lo que está bien pensado: la interfaz es consistente, la ayuda de cada pantalla explica lo justo y los informes salen rápido. Me gustaría tener una API para integrarlo con nuestros propios flujos de prueba.', 8, 1, 1, 1),
('ar@mailfalso.com', 5.0, N'Para una agencia es oro poder mostrarle al cliente, con datos, qué parte de la pieza mira la gente primero. Los mapas de calor cerraron una discusión de diseño en una sola reunión. Lo recomiendo.', 5, 1, 1, 1),
('dd@mailfalso.com', 5.0, N'Gran herramienta. Prefiero que mi reseña no se muestre en la página de inicio, pero sí que cuente para las estadísticas.', 1, 0, 0, 0);

INSERT INTO dbo.ResenaTable (id_usuario, puntaje_resena, texto_resena, fecha_creacion_resena, fecha_modificacion_resena,
                             mostrar_nombre_resena, mostrar_empresa_resena, mostrar_en_inicio_resena)
SELECT u.id_usuario, r.puntaje, r.texto, DATEADD(DAY, -r.dias_atras, GETDATE()), DATEADD(DAY, -r.dias_atras, GETDATE()),
       r.mostrar_nombre, r.mostrar_empresa, r.mostrar_inicio
FROM @r r
JOIN dbo.UsuarioTable u ON u.email_usuario = r.email;

PRINT 'Reseñas cargadas: ' + CAST(@@ROWCOUNT AS varchar(10)) + ' de 9.';
SELECT COUNT(*) AS cantidad, CAST(AVG(puntaje_resena) AS decimal(4, 2)) AS promedio FROM dbo.ResenaTable;
GO
