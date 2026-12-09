USE FalkeDB;
GO
SET NOCOUNT ON;
GO

DECLARE @t TABLE (clave varchar(100), codigo varchar(10), texto nvarchar(max));
INSERT INTO @t (clave, codigo, texto) VALUES
(N'resena_borrar', N'es', N'Borrar mi reseña'),
(N'resena_borrar', N'en', N'Delete my review'),
(N'resena_borrar', N'pt', N'Excluir minha avaliação'),
(N'resena_borrar', N'de', N'Meine Bewertung löschen'),
(N'resena_borrar_titulo', N'es', N'Borrar tu reseña'),
(N'resena_borrar_titulo', N'en', N'Delete your review'),
(N'resena_borrar_titulo', N'pt', N'Excluir sua avaliação'),
(N'resena_borrar_titulo', N'de', N'Ihre Bewertung löschen'),
(N'resena_borrar_detalle', N'es', N'Tu reseña se elimina definitivamente y deja de contar en el promedio. Si más adelante querés opinar de nuevo, podés publicar una nueva.'),
(N'resena_borrar_detalle', N'en', N'Your review is permanently deleted and no longer counts toward the average. If you want to share your opinion again later, you can publish a new one.'),
(N'resena_borrar_detalle', N'pt', N'Sua avaliação será excluída definitivamente e deixará de contar na média. Se quiser opinar novamente mais tarde, poderá publicar uma nova.'),
(N'resena_borrar_detalle', N'de', N'Ihre Bewertung wird endgültig gelöscht und zählt nicht mehr zum Durchschnitt. Wenn Sie später erneut Ihre Meinung abgeben möchten, können Sie eine neue veröffentlichen.'),
(N'resena_borrar_confirmar', N'es', N'Borrar reseña'),
(N'resena_borrar_confirmar', N'en', N'Delete review'),
(N'resena_borrar_confirmar', N'pt', N'Excluir avaliação'),
(N'resena_borrar_confirmar', N'de', N'Bewertung löschen'),
(N'resena_borrada', N'es', N'Tu reseña se borró.'),
(N'resena_borrada', N'en', N'Your review was deleted.'),
(N'resena_borrada', N'pt', N'Sua avaliação foi excluída.'),
(N'resena_borrada', N'de', N'Ihre Bewertung wurde gelöscht.'),
(N'resena_error_borrar', N'es', N'No se pudo borrar tu reseña. Intentá de nuevo.'),
(N'resena_error_borrar', N'en', N'Your review could not be deleted. Please try again.'),
(N'resena_error_borrar', N'pt', N'Não foi possível excluir sua avaliação. Tente novamente.'),
(N'resena_error_borrar', N'de', N'Ihre Bewertung konnte nicht gelöscht werden. Bitte versuchen Sie es erneut.'),
(N'bitacora_ev_resena_baja', N'es', N'Reseña eliminada'),
(N'bitacora_ev_resena_baja', N'en', N'Review deleted'),
(N'bitacora_ev_resena_baja', N'pt', N'Avaliação excluída'),
(N'bitacora_ev_resena_baja', N'de', N'Bewertung gelöscht');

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
