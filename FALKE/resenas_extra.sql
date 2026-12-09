-- 3 reseñas más de 5 estrellas para llevar el promedio a 4,68 (51,5 / 11 reseñas).
-- Se suman a las 8 que ya están cargadas (promedio actual 4,56). No crea empresas ni usuarios y no borra nada:
-- usa usuarios que ya existen (Lucía Fernández, Tomás Gutiérrez y Camila Rojas, de Lunate Inc.).
-- Si un usuario ya tiene reseña, no la duplica. Las filas nuevas quedan sin DVH: después recalcular desde Integridad.
USE FalkeDB;
GO
SET NOCOUNT ON;
GO

DECLARE @r TABLE (email nvarchar(150), puntaje decimal(2, 1), texto nvarchar(500), dias_atras int,
                  mostrar_nombre bit, mostrar_empresa bit, mostrar_inicio bit);
INSERT INTO @r (email, puntaje, texto, dias_atras, mostrar_nombre, mostrar_empresa, mostrar_inicio) VALUES
('lucia.fernandez@example.com', 5.0, N'Lo usamos para evaluar los afiches y las pantallas de una propuesta de entretenimiento. Los mapas de calor muestran enseguida qué llama la atención primero, y los informes se entienden sin ser especialista. Totalmente recomendable.', 9, 1, 1, 1),
('tomas.gutierrez@example.com', 5.0, N'Fácil de usar desde el primer día. Grabar una sesión, compararla con otras y compartir el informe con el equipo lleva muy poco tiempo. Además la interfaz está en varios idiomas, algo muy útil para nuestros colegas del exterior.', 6, 1, 0, 1),
('camila.rojas@example.com', 5.0, N'Probamos con Falke la página de lanzamiento de un evento antes de publicarla. Vimos que la gente miraba la foto y pasaba de largo el botón de entradas, así que lo movimos. Los informes son claros y ahorran muchas discusiones con el equipo.', 3, 1, 1, 1);

INSERT INTO dbo.ResenaTable (id_usuario, puntaje_resena, texto_resena, fecha_creacion_resena, fecha_modificacion_resena,
                             mostrar_nombre_resena, mostrar_empresa_resena, mostrar_en_inicio_resena)
SELECT u.id_usuario, r.puntaje, r.texto, DATEADD(DAY, -r.dias_atras, GETDATE()), DATEADD(DAY, -r.dias_atras, GETDATE()),
       r.mostrar_nombre, r.mostrar_empresa, r.mostrar_inicio
FROM @r r
JOIN dbo.UsuarioTable u ON u.email_usuario = r.email
WHERE NOT EXISTS (SELECT 1 FROM dbo.ResenaTable x WHERE x.id_usuario = u.id_usuario);

PRINT 'Reseñas agregadas: ' + CAST(@@ROWCOUNT AS varchar(10)) + ' de 3.';
SELECT COUNT(*) AS cantidad, CAST(AVG(puntaje_resena) AS decimal(4, 2)) AS promedio FROM dbo.ResenaTable;
GO
