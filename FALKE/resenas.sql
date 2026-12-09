-- Reseñas de usuarios ("Tu reseña"): tabla, integridad (DVH/DVV) y textos en los 4 idiomas.
-- Se puede ejecutar más de una vez sin problema.
USE FalkeDB;
GO
SET NOCOUNT ON;
GO

IF OBJECT_ID(N'dbo.ResenaTable', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[ResenaTable](
        [id_resena] [int] IDENTITY(1,1) NOT NULL,
        [id_usuario] [int] NOT NULL,
        [puntaje_resena] [decimal](2, 1) NOT NULL,
        [texto_resena] [nvarchar](500) NOT NULL,
        [fecha_creacion_resena] [datetime] NOT NULL,
        [fecha_modificacion_resena] [datetime] NOT NULL,
        [mostrar_nombre_resena] [bit] NOT NULL,
        [mostrar_empresa_resena] [bit] NOT NULL,
        [mostrar_en_inicio_resena] [bit] NOT NULL,
        [DVH] [varchar](64) NULL,
        CONSTRAINT [PK_ResenaTable] PRIMARY KEY CLUSTERED ([id_resena] ASC),
        CONSTRAINT [UQ_ResenaTable_usuario] UNIQUE ([id_usuario]),
        CONSTRAINT [FK_ResenaTable_Usuario] FOREIGN KEY ([id_usuario]) REFERENCES [dbo].[UsuarioTable]([id_usuario]),
        CONSTRAINT [CK_ResenaTable_puntaje] CHECK ([puntaje_resena] >= 0 AND [puntaje_resena] <= 5 AND (([puntaje_resena] * 2) = FLOOR([puntaje_resena] * 2)))
    );
END
-- Versión anterior de la tabla: tenía una columna de rol que ya no se usa.
IF COL_LENGTH(N'dbo.ResenaTable', N'mostrar_rol_resena') IS NOT NULL
    ALTER TABLE dbo.ResenaTable DROP COLUMN mostrar_rol_resena;
GO

-- Fila de control de integridad (tabla vacía: DVV 0, 0 registros), igual que el resto de las tablas con DVH.
IF NOT EXISTS (SELECT 1 FROM dbo.IntegridadTable WHERE tabla_integridad = N'Resena')
    INSERT INTO dbo.IntegridadTable (tabla_integridad, dvv_integridad, cantidad_registros_integridad) VALUES (N'Resena', N'0', 0);
GO

DECLARE @t TABLE (clave varchar(100), codigo varchar(10), texto nvarchar(max));
INSERT INTO @t (clave, codigo, texto) VALUES
(N'app_mi_resena', N'es', N'Tu reseña'),
(N'app_mi_resena', N'en', N'Your review'),
(N'app_mi_resena', N'pt', N'Sua avaliação'),
(N'app_mi_resena', N'de', N'Ihre Bewertung'),
(N'resena_subtitulo', N'es', N'Contanos qué te parece Falke. Si querés, tu opinión se muestra en la página de inicio.'),
(N'resena_subtitulo', N'en', N'Tell us what you think of Falke. If you want, your opinion is shown on the home page.'),
(N'resena_subtitulo', N'pt', N'Conte-nos o que você acha do Falke. Se quiser, sua opinião aparece na página inicial.'),
(N'resena_subtitulo', N'de', N'Teilen Sie uns mit, was Sie von Falke halten. Wenn Sie möchten, wird Ihre Meinung auf der Startseite angezeigt.'),
(N'resena_tarjeta_titulo', N'es', N'Tu opinión sobre Falke'),
(N'resena_tarjeta_titulo', N'en', N'Your opinion of Falke'),
(N'resena_tarjeta_titulo', N'pt', N'Sua opinião sobre o Falke'),
(N'resena_tarjeta_titulo', N'de', N'Ihre Meinung zu Falke'),
(N'resena_estado_sin', N'es', N'Todavía no publicaste tu reseña.'),
(N'resena_estado_sin', N'en', N'You have not published your review yet.'),
(N'resena_estado_sin', N'pt', N'Você ainda não publicou sua avaliação.'),
(N'resena_estado_sin', N'de', N'Sie haben Ihre Bewertung noch nicht veröffentlicht.'),
(N'resena_estado_publicada', N'es', N'Reseña publicada'),
(N'resena_estado_publicada', N'en', N'Review published'),
(N'resena_estado_publicada', N'pt', N'Avaliação publicada'),
(N'resena_estado_publicada', N'de', N'Bewertung veröffentlicht'),
(N'resena_estado_sin_etiqueta', N'es', N'Sin publicar'),
(N'resena_estado_sin_etiqueta', N'en', N'Not published'),
(N'resena_estado_sin_etiqueta', N'pt', N'Não publicada'),
(N'resena_estado_sin_etiqueta', N'de', N'Nicht veröffentlicht'),
(N'resena_ultima_actualizacion', N'es', N'Última actualización: {0}'),
(N'resena_ultima_actualizacion', N'en', N'Last updated: {0}'),
(N'resena_ultima_actualizacion', N'pt', N'Última atualização: {0}'),
(N'resena_ultima_actualizacion', N'de', N'Zuletzt aktualisiert: {0}'),
(N'resena_puntaje', N'es', N'Tu puntaje'),
(N'resena_puntaje', N'en', N'Your rating'),
(N'resena_puntaje', N'pt', N'Sua nota'),
(N'resena_puntaje', N'de', N'Ihre Bewertung in Sternen'),
(N'resena_puntaje_aria', N'es', N'Puntaje de tu reseña, de 0 a 5 estrellas, de a media estrella'),
(N'resena_puntaje_aria', N'en', N'Rating of your review, from 0 to 5 stars, in half-star steps'),
(N'resena_puntaje_aria', N'pt', N'Nota da sua avaliação, de 0 a 5 estrelas, de meia em meia estrela'),
(N'resena_puntaje_aria', N'de', N'Bewertung von 0 bis 5 Sternen, in halben Schritten'),
(N'resena_puntaje_detalle', N'es', N'Elegí de 0 a 5 estrellas, de a media estrella. Podés arrastar o usar las flechas del teclado.'),
(N'resena_puntaje_detalle', N'en', N'Choose from 0 to 5 stars, in half-star steps. You can drag or use the arrow keys.'),
(N'resena_puntaje_detalle', N'pt', N'Escolha de 0 a 5 estrelas, de meia em meia estrela. Você pode arrastar ou usar as setas do teclado.'),
(N'resena_puntaje_detalle', N'de', N'Wählen Sie von 0 bis 5 Sterne in halben Schritten. Sie können ziehen oder die Pfeiltasten verwenden.'),
(N'resena_puntaje_valor', N'es', N'{0} de 5 estrellas'),
(N'resena_puntaje_valor', N'en', N'{0} of 5 stars'),
(N'resena_puntaje_valor', N'pt', N'{0} de 5 estrelas'),
(N'resena_puntaje_valor', N'de', N'{0} von 5 Sternen'),
(N'resena_datos_titulo', N'es', N'Qué datos tuyos se muestran'),
(N'resena_datos_titulo', N'en', N'Which of your details are shown'),
(N'resena_datos_titulo', N'pt', N'Quais dos seus dados são exibidos'),
(N'resena_datos_titulo', N'de', N'Welche Ihrer Angaben angezeigt werden'),
(N'resena_datos_detalle', N'es', N'Marcá lo que querés que se vea junto a tu reseña. Si no marcás nada, se muestra como anónima y se usa igualmente para estadísticas.'),
(N'resena_datos_detalle', N'en', N'Tick what you want to appear next to your review. If you tick nothing, it is shown as anonymous and is still used for statistics.'),
(N'resena_datos_detalle', N'pt', N'Marque o que você quer que apareça junto à sua avaliação. Se não marcar nada, ela aparece como anônima e é usada do mesmo modo para estatísticas.'),
(N'resena_datos_detalle', N'de', N'Markieren Sie, was neben Ihrer Bewertung erscheinen soll. Wenn Sie nichts markieren, wird sie anonym angezeigt und trotzdem für Statistiken verwendet.'),
(N'resena_mostrar_nombre', N'es', N'Mi nombre y apellido'),
(N'resena_mostrar_nombre', N'en', N'My first and last name'),
(N'resena_mostrar_nombre', N'pt', N'Meu nome e sobrenome'),
(N'resena_mostrar_nombre', N'de', N'Mein Vor- und Nachname'),
(N'resena_mostrar_empresa', N'es', N'Mi empresa'),
(N'resena_mostrar_empresa', N'en', N'My company'),
(N'resena_mostrar_empresa', N'pt', N'Minha empresa'),
(N'resena_mostrar_empresa', N'de', N'Mein Unternehmen'),
(N'resena_inicio_titulo', N'es', N'Dónde se muestra'),
(N'resena_inicio_titulo', N'en', N'Where it is shown'),
(N'resena_inicio_titulo', N'pt', N'Onde é exibida'),
(N'resena_inicio_titulo', N'de', N'Wo sie angezeigt wird'),
(N'resena_mostrar_inicio', N'es', N'Mostrar mi reseña en la página de inicio'),
(N'resena_mostrar_inicio', N'en', N'Show my review on the home page'),
(N'resena_mostrar_inicio', N'pt', N'Mostrar minha avaliação na página inicial'),
(N'resena_mostrar_inicio', N'de', N'Meine Bewertung auf der Startseite anzeigen'),
(N'resena_texto', N'es', N'Tu comentario'),
(N'resena_texto', N'en', N'Your comment'),
(N'resena_texto', N'pt', N'Seu comentário'),
(N'resena_texto', N'de', N'Ihr Kommentar'),
(N'resena_texto_ayuda', N'es', N'Contá cómo fue tu experiencia con Falke (hasta {0} caracteres).'),
(N'resena_texto_ayuda', N'en', N'Tell us about your experience with Falke (up to {0} characters).'),
(N'resena_texto_ayuda', N'pt', N'Conte como foi sua experiência com o Falke (até {0} caracteres).'),
(N'resena_texto_ayuda', N'de', N'Berichten Sie von Ihrer Erfahrung mit Falke (bis zu {0} Zeichen).'),
(N'resena_contador', N'es', N'{0} de {1} caracteres'),
(N'resena_contador', N'en', N'{0} of {1} characters'),
(N'resena_contador', N'pt', N'{0} de {1} caracteres'),
(N'resena_contador', N'de', N'{0} von {1} Zeichen'),
(N'resena_publicar', N'es', N'Publicar'),
(N'resena_publicar', N'en', N'Publish'),
(N'resena_publicar', N'pt', N'Publicar'),
(N'resena_publicar', N'de', N'Veröffentlichen'),
(N'resena_actualizar', N'es', N'Actualizar'),
(N'resena_actualizar', N'en', N'Update'),
(N'resena_actualizar', N'pt', N'Atualizar'),
(N'resena_actualizar', N'de', N'Aktualisieren'),
(N'resena_publicada', N'es', N'Tu reseña se publicó. ¡Gracias por tu opinión!'),
(N'resena_publicada', N'en', N'Your review was published. Thank you for your feedback!'),
(N'resena_publicada', N'pt', N'Sua avaliação foi publicada. Obrigado pela sua opinião!'),
(N'resena_publicada', N'de', N'Ihre Bewertung wurde veröffentlicht. Vielen Dank für Ihr Feedback!'),
(N'resena_actualizada', N'es', N'Tu reseña se actualizó.'),
(N'resena_actualizada', N'en', N'Your review was updated.'),
(N'resena_actualizada', N'pt', N'Sua avaliação foi atualizada.'),
(N'resena_actualizada', N'de', N'Ihre Bewertung wurde aktualisiert.'),
(N'resena_error_guardar', N'es', N'No se pudo guardar tu reseña. Intentá de nuevo.'),
(N'resena_error_guardar', N'en', N'Your review could not be saved. Please try again.'),
(N'resena_error_guardar', N'pt', N'Não foi possível salvar sua avaliação. Tente novamente.'),
(N'resena_error_guardar', N'de', N'Ihre Bewertung konnte nicht gespeichert werden. Bitte versuchen Sie es erneut.'),
(N'resena_error_cargar', N'es', N'No se pudo cargar tu reseña.'),
(N'resena_error_cargar', N'en', N'Your review could not be loaded.'),
(N'resena_error_cargar', N'pt', N'Não foi possível carregar sua avaliação.'),
(N'resena_error_cargar', N'de', N'Ihre Bewertung konnte nicht geladen werden.'),
(N'resena_error_puntaje', N'es', N'El puntaje debe estar entre 0 y 5, de a media estrella.'),
(N'resena_error_puntaje', N'en', N'The rating must be between 0 and 5, in half-star steps.'),
(N'resena_error_puntaje', N'pt', N'A nota deve estar entre 0 e 5, de meia em meia estrela.'),
(N'resena_error_puntaje', N'de', N'Die Bewertung muss zwischen 0 und 5 liegen, in halben Schritten.'),
(N'resena_error_texto_vacio', N'es', N'Escribí un comentario para tu reseña.'),
(N'resena_error_texto_vacio', N'en', N'Write a comment for your review.'),
(N'resena_error_texto_vacio', N'pt', N'Escreva um comentário para a sua avaliação.'),
(N'resena_error_texto_vacio', N'de', N'Schreiben Sie einen Kommentar zu Ihrer Bewertung.'),
(N'resena_error_texto_largo', N'es', N'El comentario no puede superar los {0} caracteres.'),
(N'resena_error_texto_largo', N'en', N'The comment cannot exceed {0} characters.'),
(N'resena_error_texto_largo', N'pt', N'O comentário não pode ultrapassar {0} caracteres.'),
(N'resena_error_texto_largo', N'de', N'Der Kommentar darf {0} Zeichen nicht überschreiten.'),
(N'resena_error_usuario', N'es', N'No se encontró tu usuario.'),
(N'resena_error_usuario', N'en', N'Your user could not be found.'),
(N'resena_error_usuario', N'pt', N'Não foi possível encontrar seu usuário.'),
(N'resena_error_usuario', N'de', N'Ihr Benutzer wurde nicht gefunden.'),
(N'resena_emergencia', N'es', N'El acceso de emergencia no tiene un perfil de usuario, por eso no puede dejar una reseña.'),
(N'resena_emergencia', N'en', N'The emergency access has no user profile, so it cannot leave a review.'),
(N'resena_emergencia', N'pt', N'O acesso de emergência não tem perfil de usuário, por isso não pode deixar uma avaliação.'),
(N'resena_emergencia', N'de', N'Der Notzugang hat kein Benutzerprofil und kann daher keine Bewertung abgeben.'),
(N'bitacora_ev_resena_alta', N'es', N'Reseña publicada'),
(N'bitacora_ev_resena_alta', N'en', N'Review published'),
(N'bitacora_ev_resena_alta', N'pt', N'Avaliação publicada'),
(N'bitacora_ev_resena_alta', N'de', N'Bewertung veröffentlicht'),
(N'bitacora_ev_resena_modificacion', N'es', N'Reseña actualizada'),
(N'bitacora_ev_resena_modificacion', N'en', N'Review updated'),
(N'bitacora_ev_resena_modificacion', N'pt', N'Avaliação atualizada'),
(N'bitacora_ev_resena_modificacion', N'de', N'Bewertung aktualisiert'),
(N'bitacora_mod_resenas', N'es', N'Reseñas'),
(N'bitacora_mod_resenas', N'en', N'Reviews'),
(N'bitacora_mod_resenas', N'pt', N'Avaliações'),
(N'bitacora_mod_resenas', N'de', N'Bewertungen'),
(N'ayuda_miresena', N'es', N'Esta es la pantalla para dejar tu reseña sobre Falke.
Tu reseña tiene un puntaje, un comentario y las opciones de qué datos tuyos se muestran. Cada usuario tiene una sola reseña, y podés actualizarla cuando quieras.
- Con las estrellas elegís el puntaje de 0 a 5, de a media estrella. Podés hacer clic, arrastrar o usar las flechas del teclado.
- Con "Mi nombre y apellido" y "Mi empresa" elegís qué se ve junto a tu reseña. Si no marcás ninguno, se muestra como anónima, pero igualmente se usa para estadísticas.
- Con "Mostrar mi reseña en la página de inicio" decidís si aparece allí. Si la desmarcás, queda guardada pero oculta.
- El botón dice "Publicar" la primera vez y "Actualizar" cuando ya tenés una reseña publicada.
Para dejar tu reseña:
1. Elegí el puntaje con las estrellas.
2. Escribí tu comentario.
3. Marcá qué datos tuyos se muestran y si va a la página de inicio.
4. Presioná "Publicar" (o "Actualizar").'),
(N'ayuda_miresena', N'en', N'This is the screen to leave your review of Falke.
Your review has a rating, a comment and the options for which of your details are shown. Each user has a single review, and you can update it whenever you like.
- With the stars you choose the rating from 0 to 5, in half-star steps. You can click, drag or use the arrow keys.
- With "My first and last name" and "My company" you choose what is shown next to your review. If you tick none, it is shown as anonymous, but it is still used for statistics.
- With "Show my review on the home page" you decide whether it appears there. If you untick it, it stays saved but hidden.
- The button says "Publish" the first time and "Update" once you already have a published review.
To leave your review:
1. Choose the rating with the stars.
2. Write your comment.
3. Tick which of your details are shown and whether it goes on the home page.
4. Press "Publish" (or "Update").'),
(N'ayuda_miresena', N'pt', N'Esta é a tela para deixar sua avaliação sobre o Falke.
Sua avaliação tem uma nota, um comentário e as opções de quais dos seus dados são exibidos. Cada usuário tem uma única avaliação, e você pode atualizá-la quando quiser.
- Com as estrelas você escolhe a nota de 0 a 5, de meia em meia estrela. Você pode clicar, arrastar ou usar as setas do teclado.
- Com "Meu nome e sobrenome" e "Minha empresa" você escolhe o que aparece junto à sua avaliação. Se não marcar nenhum, ela aparece como anônima, mas continua sendo usada para estatísticas.
- Com "Mostrar minha avaliação na página inicial" você decide se ela aparece lá. Se desmarcar, ela fica salva, mas oculta.
- O botão diz "Publicar" na primeira vez e "Atualizar" quando você já tem uma avaliação publicada.
Para deixar sua avaliação:
1. Escolha a nota com as estrelas.
2. Escreva seu comentário.
3. Marque quais dos seus dados são exibidos e se ela vai para a página inicial.
4. Pressione "Publicar" (ou "Atualizar").'),
(N'ayuda_miresena', N'de', N'Auf dieser Seite geben Sie Ihre Bewertung zu Falke ab.
Ihre Bewertung besteht aus einer Sternebewertung, einem Kommentar und den Optionen, welche Ihrer Angaben angezeigt werden. Jeder Benutzer hat nur eine Bewertung, die Sie jederzeit aktualisieren können.
- Mit den Sternen wählen Sie die Bewertung von 0 bis 5 in halben Schritten. Sie können klicken, ziehen oder die Pfeiltasten verwenden.
- Mit "Mein Vor- und Nachname" und "Mein Unternehmen" wählen Sie, was neben Ihrer Bewertung angezeigt wird. Wenn Sie nichts markieren, wird sie anonym angezeigt, wird aber trotzdem für Statistiken verwendet.
- Mit "Meine Bewertung auf der Startseite anzeigen" entscheiden Sie, ob sie dort erscheint. Wenn Sie es abwählen, bleibt sie gespeichert, aber verborgen.
- Die Schaltfläche heißt beim ersten Mal "Veröffentlichen" und danach "Aktualisieren".
So geben Sie Ihre Bewertung ab:
1. Wählen Sie die Bewertung mit den Sternen.
2. Schreiben Sie Ihren Kommentar.
3. Markieren Sie, welche Ihrer Angaben angezeigt werden und ob sie auf die Startseite kommt.
4. Drücken Sie "Veröffentlichen" (oder "Aktualisieren").'),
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

PRINT 'Listo: tabla de reseñas, integridad y textos cargados.';
GO
