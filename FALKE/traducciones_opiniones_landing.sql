USE FalkeDB;
GO
SET NOCOUNT ON;
GO

DECLARE @t TABLE (clave varchar(100), codigo varchar(10), texto nvarchar(max));
INSERT INTO @t (clave, codigo, texto) VALUES
(N'default_opiniones_titulo', N'es', N'Lo que opinan nuestros usuarios'),
(N'default_opiniones_titulo', N'en', N'What our users say'),
(N'default_opiniones_titulo', N'pt', N'O que dizem nossos usuários'),
(N'default_opiniones_titulo', N'de', N'Was unsere Nutzer sagen'),
(N'default_opiniones_basado', N'es', N'Basado en {0} opiniones'),
(N'default_opiniones_basado', N'en', N'Based on {0} reviews'),
(N'default_opiniones_basado', N'pt', N'Com base em {0} avaliações'),
(N'default_opiniones_basado', N'de', N'Basierend auf {0} Bewertungen'),
(N'default_opiniones_basado_una', N'es', N'Basado en 1 opinión'),
(N'default_opiniones_basado_una', N'en', N'Based on 1 review'),
(N'default_opiniones_basado_una', N'pt', N'Com base em 1 avaliação'),
(N'default_opiniones_basado_una', N'de', N'Basierend auf 1 Bewertung'),
(N'default_opiniones_promedio_aria', N'es', N'Puntaje promedio: {0} de 5 estrellas'),
(N'default_opiniones_promedio_aria', N'en', N'Average rating: {0} out of 5 stars'),
(N'default_opiniones_promedio_aria', N'pt', N'Nota média: {0} de 5 estrelas'),
(N'default_opiniones_promedio_aria', N'de', N'Durchschnittliche Bewertung: {0} von 5 Sternen'),
(N'default_opiniones_anterior', N'es', N'Opiniones anteriores'),
(N'default_opiniones_anterior', N'en', N'Previous reviews'),
(N'default_opiniones_anterior', N'pt', N'Avaliações anteriores'),
(N'default_opiniones_anterior', N'de', N'Vorherige Bewertungen'),
(N'default_opiniones_siguiente', N'es', N'Opiniones siguientes'),
(N'default_opiniones_siguiente', N'en', N'Next reviews'),
(N'default_opiniones_siguiente', N'pt', N'Próximas avaliações'),
(N'default_opiniones_siguiente', N'de', N'Nächste Bewertungen'),
(N'default_opiniones_lista', N'es', N'Opiniones de usuarios'),
(N'default_opiniones_lista', N'en', N'User reviews'),
(N'default_opiniones_lista', N'pt', N'Avaliações de usuários'),
(N'default_opiniones_lista', N'de', N'Bewertungen von Nutzern');

UPDATE tr SET tr.texto_traduccion = t.texto, tr.pendiente_traduccion = 0, tr.origen_traduccion = 'resx'
FROM dbo.TraduccionTable tr
JOIN dbo.IdiomaTable i ON i.id_idioma = tr.id_idioma
JOIN @t t ON t.codigo = i.codigo_idioma AND t.clave = tr.codigo_clave_traduccion;

INSERT INTO dbo.TraduccionTable (codigo_clave_traduccion, id_idioma, texto_traduccion, pendiente_traduccion, origen_traduccion)
SELECT t.clave, i.id_idioma, t.texto, 0, 'resx'
FROM @t t
JOIN dbo.IdiomaTable i ON i.codigo_idioma = t.codigo
WHERE NOT EXISTS (SELECT 1 FROM dbo.TraduccionTable tr WHERE tr.codigo_clave_traduccion = t.clave AND tr.id_idioma = i.id_idioma);
GO
