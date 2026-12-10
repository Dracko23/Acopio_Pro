((root) => {
  const namespace = (root.LactoRutaModules ||= {});
  const cards = [
    { category: 'Cadena de frío', question: 'Recibes un bidón y el termómetro marca 8.6 °C. ¿Qué haces antes de aceptar la leche?', answer: 'Registra la temperatura, separa el lote para revisión y confirma el procedimiento del centro. En esta simulación, por encima de 8 °C se marca como observada; los umbrales deben validarse con el reglamento local.' },
    { category: 'Prueba de alcohol', question: 'La prueba de alcohol no pasa. ¿Cómo evitas mezclar esta leche con el resto?', answer: 'Identifica el lote, regístralo como rechazado, anota el resultado de la prueba e informa al responsable de calidad antes de continuar.' },
    { category: 'Registro y trazabilidad', question: 'No hay señal en la comunidad y necesitas registrar una entrega. ¿Qué datos dejarías anotados?', answer: 'Productor, comunidad, jornada, litros, hora, código de lote y control de calidad. El registro queda guardado en este equipo para consultarlo más tarde.' }
  ];

  function renderInteraction({ card, answer, revealed, escapeHtml }) {
    if (!revealed) {
      return `<label class="field-label" for="recall-answer">Escribe o piensa tu respuesta antes de revelarla</label><textarea class="field-textarea" id="recall-answer" placeholder="¿Qué revisarías o registrarías?">${escapeHtml(answer)}</textarea><div class="recall-actions"><button class="primary-button" data-action="reveal-answer">Ver respuesta de referencia</button></div>`;
    }
    return `<div class="answer-panel"><strong>Tu respuesta</strong><p>${escapeHtml(answer)}</p></div><div class="answer-panel"><strong>Respuesta de referencia</strong><p>${escapeHtml(card.answer)}</p></div><p class="rating-title">¿Cómo te fue al recordarlo?</p><div class="rating-buttons"><button class="rating-button" data-rating="Olvidado">Necesito repasar</button><button class="rating-button" data-rating="Bien">Lo recordé</button><button class="rating-button" data-rating="Fácil">Me resultó fácil</button></div>`;
  }

  function renderHistory(history, escapeHtml) {
    if (!history.length) return '<div class="empty-state" style="padding: 17px 4px">Tus repasos aparecerán aquí.</div>';
    return history.slice(-4).reverse().map((entry) => `<div class="history-item"><span>${escapeHtml(entry.category)}</span><strong>${escapeHtml(entry.rating)}</strong></div>`).join('');
  }

  namespace.activeRecall = {
    cards,
    renderInteraction,
    renderHistory,
    recordRating(key, history, card, rating) {
      const next = [...history, { category: card.category, rating, date: new Date().toISOString() }];
      root.localStorage.setItem(key, JSON.stringify(next));
      return next;
    }
  };
})(window);
