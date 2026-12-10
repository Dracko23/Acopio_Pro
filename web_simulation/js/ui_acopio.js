((root) => {
  const namespace = (root.LactoRutaModules ||= {});

  function escapeHtml(value = '') {
    return String(value).replace(/[&<>"']/g, (char) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[char]);
  }

  function initials(name) {
    return String(name).split(/\s+/).slice(0, 2).map((part) => part[0] || '').join('').toUpperCase();
  }

  function statusClass(status) {
    return `status-${String(status).toLocaleLowerCase()}`;
  }

  function statusPill(status) {
    return `<span class="status-pill ${statusClass(status)}">${escapeHtml(status)}</span>`;
  }

  function pageHeading(kicker, title, subtitle, action = '') {
    return `<div class="page-heading"><div class="heading-copy"><p class="page-kicker">${kicker}</p><h1>${title}</h1><p class="page-subtitle">${subtitle}</p></div>${action}</div>`;
  }

  function qualityStatus(temp, density, alcohol) {
    if (!alcohol || temp > 10) return 'Rechazada';
    if (temp > 8 || density < 1.028 || density > 1.033) return 'Observada';
    return 'Aceptada';
  }

  function statCard(label, value, foot, icon) {
    return `<article class="stat-card"><div class="stat-top"><span>${label}</span><span class="stat-icon">${icon}</span></div><p class="stat-value">${value}</p><p class="stat-foot">${foot}</p></article>`;
  }

  function dashboardRow(record) {
    return `<div class="delivery-row"><div class="delivery-person"><span class="person-avatar">${initials(record.producer)}</span><span><strong>${escapeHtml(record.producer)}</strong><small>${escapeHtml(record.community)} · ${record.time}</small></span></div><span class="table-secondary">${escapeHtml(record.lot)}</span><span class="table-primary">${Number(record.liters).toFixed(1)} L</span>${statusPill(record.status)}</div>`;
  }

  function deliveryRow(record) {
    return `<div class="record-item"><div class="delivery-person"><span class="person-avatar">${initials(record.producer)}</span><span><strong>${escapeHtml(record.producer)}</strong><small>${escapeHtml(record.lot)} · ${record.demo ? 'Muestra' : 'Registro local'}</small><span class="mobile-record-meta">${escapeHtml(record.community)} · ${record.time}</span></span></div><span class="record-date"><span class="table-primary">${escapeHtml(record.community)}</span><span class="table-secondary">Hoy · ${record.time}</span></span><span class="record-liters table-primary">${Number(record.liters).toFixed(1)} L</span>${statusPill(record.status)}<span class="row-actions"><button class="icon-button" data-action="edit-record" data-id="${record.id}" title="Editar entrega" aria-label="Editar entrega de ${escapeHtml(record.producer)}">✎</button><button class="icon-button" data-action="delete-record" data-id="${record.id}" title="Eliminar entrega" aria-label="Eliminar entrega de ${escapeHtml(record.producer)}">⌫</button></span></div>`;
  }

  function producerCard(producer, total) {
    return `<article class="producer-card"><div class="producer-card-top"><span class="person-avatar">${initials(producer.name)}</span><span><h3>${escapeHtml(producer.name)}</h3><p class="producer-location">${escapeHtml(producer.community)} · ${escapeHtml(producer.route)}</p></span></div><div class="producer-meta"><span>${escapeHtml(producer.code)}</span><span><strong>${total.toFixed(1)} L</strong> registrados</span></div></article>`;
  }

  function deliveryFormFields({ producerOptions, record, time }) {
    return `<div class="form-field full"><label for="record-producer">Productor *</label><select class="field-control" id="record-producer" required><option value="" disabled ${record ? '' : 'selected'}>Selecciona un productor</option>${producerOptions}</select><small>¿No aparece? Puedes agregarlo desde Productores.</small></div>
      <div class="form-field"><label for="record-liters">Litros recibidos *</label><input class="field-control" id="record-liters" type="number" inputmode="decimal" min="0.1" max="5000" step="0.1" placeholder="Ej. 45.5" value="${record ? Number(record.liters) : ''}" required></div>
      <div class="form-field"><label for="record-time">Hora de recepción</label><input class="field-control" id="record-time" type="time" value="${time}" required></div>
      <div class="form-field"><label for="record-temp">Temperatura (°C) *</label><input class="field-control" id="record-temp" type="number" inputmode="decimal" min="-2" max="45" step="0.1" value="${record ? record.temp : '4.2'}" required><small>Registra la lectura del termómetro.</small></div>
      <div class="form-field"><label for="record-density">Densidad *</label><input class="field-control" id="record-density" type="number" inputmode="decimal" min="1.015" max="1.045" step="0.001" value="${record ? record.density : '1.031'}" required></div>
      <div class="form-field full"><span class="field-label">Resultado de prueba de alcohol</span><label class="check-row"><input id="record-alcohol" type="checkbox" ${record?.alcohol !== false ? 'checked' : ''}><span>La prueba fue aprobada</span></label></div>
      <div class="form-field full"><label for="record-notes">Observación o motivo de rechazo</label><textarea class="field-textarea" style="min-height:66px" id="record-notes" placeholder="Anota algo que ayude a recordar esta entrega">${escapeHtml(record?.notes || '')}</textarea><small>Si el lote se rechaza, escribe el motivo para dejarlo registrado.</small></div>
      <div class="form-field full"><span class="field-label">Estado sugerido</span><div class="quality-preview" id="quality-preview">✓ <span>Lectura dentro de parámetros</span></div><small>La app propone una clasificación según los datos registrados; puedes confirmar el caso al guardar.</small><div id="quality-confirm-slot"></div></div>
      <div class="form-field full"><div class="form-error" id="form-error" role="alert"></div></div>`;
  }

  namespace.ui = { escapeHtml, initials, statusClass, statusPill, pageHeading, qualityStatus, statCard, dashboardRow, deliveryRow, producerCard, deliveryFormFields };
})(window);
