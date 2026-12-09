USE FalkeDB;
GO
SET NOCOUNT ON;
GO

DECLARE @t TABLE (clave varchar(100), codigo varchar(10), texto nvarchar(max));
INSERT INTO @t (clave, codigo, texto) VALUES
(N'resena_datos_detalle', N'es', N'Marcá lo que querés que se vea junto a tu reseña. Si no marcás nada, se muestra como anónima y se usa igualmente para estadísticas.'),
(N'resena_datos_detalle', N'en', N'Tick what you want to appear next to your review. If you tick nothing, it is shown as anonymous and is still used for statistics.'),
(N'resena_datos_detalle', N'pt', N'Marque o que você quer que apareça junto à sua avaliação. Se não marcar nada, ela aparece como anônima e é usada do mesmo modo para estatísticas.'),
(N'resena_datos_detalle', N'de', N'Markieren Sie, was neben Ihrer Bewertung erscheinen soll. Wenn Sie nichts markieren, wird sie anonym angezeigt und trotzdem für Statistiken verwendet.'),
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
(N'resena_mostrar_nombre', N'es', N'Mi nombre y apellido'),
(N'resena_mostrar_nombre', N'en', N'My first and last name'),
(N'resena_mostrar_nombre', N'pt', N'Meu nome e sobrenome'),
(N'resena_mostrar_nombre', N'de', N'Mein Vor- und Nachname'),
(N'resena_mostrar_inicio', N'es', N'Mostrar mi reseña en la página de inicio'),
(N'resena_mostrar_inicio', N'en', N'Show my review on the home page'),
(N'resena_mostrar_inicio', N'pt', N'Mostrar minha avaliação na página inicial'),
(N'resena_mostrar_inicio', N'de', N'Meine Bewertung auf der Startseite anzeigen');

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

