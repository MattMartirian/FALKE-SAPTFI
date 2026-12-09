USE FalkeDB;
GO
SET NOCOUNT ON;
GO

DECLARE @t TABLE (clave varchar(100), codigo varchar(10), texto nvarchar(max));
INSERT INTO @t (clave, codigo, texto) VALUES
(N'app_opiniones', N'es', N'Opiniones'),
(N'app_opiniones', N'en', N'Feedback'),
(N'app_opiniones', N'pt', N'Opiniões'),
(N'app_opiniones', N'de', N'Feedback'),
(N'resena_vista_previa_titulo', N'es', N'Así se verá en la página de inicio'),
(N'resena_vista_previa_titulo', N'en', N'This is how it will look on the home page'),
(N'resena_vista_previa_titulo', N'pt', N'Assim ela aparecerá na página inicial'),
(N'resena_vista_previa_titulo', N'de', N'So wird sie auf der Startseite aussehen'),
(N'resena_vista_previa_vacia', N'es', N'Tu comentario va a aparecer acá.'),
(N'resena_vista_previa_vacia', N'en', N'Your comment will appear here.'),
(N'resena_vista_previa_vacia', N'pt', N'Seu comentário vai aparecer aqui.'),
(N'resena_vista_previa_vacia', N'de', N'Ihr Kommentar erscheint hier.'),
(N'resena_anonimo', N'es', N'Usuario anónimo'),
(N'resena_anonimo', N'en', N'Anonymous user'),
(N'resena_anonimo', N'pt', N'Usuário anônimo'),
(N'resena_anonimo', N'de', N'Anonymer Benutzer'),
(N'resena_vista_previa_oculta', N'es', N'Tu reseña no se va a mostrar en la página de inicio porque la casilla está desmarcada.'),
(N'resena_vista_previa_oculta', N'en', N'Your review will not be shown on the home page because the box is unticked.'),
(N'resena_vista_previa_oculta', N'pt', N'Sua avaliação não será exibida na página inicial porque a caixa está desmarcada.'),
(N'resena_vista_previa_oculta', N'de', N'Ihre Bewertung wird nicht auf der Startseite angezeigt, weil das Kästchen nicht markiert ist.');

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
