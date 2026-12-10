(() => {
  const STORAGE_KEY = 'lactoruta-v1-web-demo';
  const CONNECTION_KEY = 'lactoruta-v1-demo-connection';
  const modules = window.LactoRutaModules || {};
  const storageModule = modules.storage;
  const stateModule = modules.state;
  const uiModule = modules.ui;
  const recallModule = modules.activeRecall;
  const today = new Date();
  const dateLabel = new Intl.DateTimeFormat('es-BO', { day: 'numeric', month: 'long', year: 'numeric' }).format(today);
  const weekdayLabel = new Intl.DateTimeFormat('es-BO', { weekday: 'long' }).format(today).toLocaleUpperCase('es-BO');
  const isoToday = `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, '0')}-${String(today.getDate()).padStart(2, '0')}`;
  const demoRecords = [
    { id: 'demo-1', producer: 'Juan Carlos Méndez', community: 'Erquis', route: 'San Lorenzo Norte', liters: 85.5, temp: 4.2, density: 1.031, alcohol: true, status: 'Aceptada', time: '05:50', lot: 'LR-TJ-001', notes: 'Recepción dentro de parámetros.' },
    { id: 'demo-2', producer: 'María Elena Flores', community: 'Canasmoro', route: 'San Lorenzo Norte', liters: 62, temp: 8.4, density: 1.029, alcohol: true, status: 'Observada', time: '06:15', lot: 'LR-TJ-002', notes: 'Temperatura en zona de precaución; revisar enfriado.' },
    { id: 'demo-3', producer: 'Lucía Aramayo', community: 'Tomatitas', route: 'San Lorenzo Norte', liters: 48, temp: 3.9, density: 1.032, alcohol: true, status: 'Aceptada', time: '06:42', lot: 'LR-TJ-003', notes: 'Recepción dentro de parámetros.' },
    { id: 'demo-4', producer: 'Roberto Tolaba', community: 'Coimata', route: 'Valle Coimata', liters: 71, temp: 11.2, density: 1.027, alcohol: false, status: 'Rechazada', time: '07:05', lot: 'LR-TJ-004', notes: 'Prueba de alcohol no aprobada; separar el lote.' },
    { id: 'demo-5', producer: 'Pedro Pablo Gareca', community: 'Rancho Norte', route: 'Valle Coimata', liters: 54, temp: 4.5, density: 1.030, alcohol: true, status: 'Aceptada', time: '07:22', lot: 'LR-TJ-005', notes: 'Recepción dentro de parámetros.' },
    { id: 'demo-6', producer: 'Carmen Rosa Vaca', community: 'Tolomosa', route: 'Cercado Rural', liters: 66, temp: 8.1, density: 1.031, alcohol: true, status: 'Observada', time: '07:38', lot: 'LR-TJ-006', notes: 'Confirmar temperatura y registrar observación.' }
  ].map((record) => ({ ...record, date: isoToday, demo: true }));
  const demoProducers = [
    { name: 'Juan Carlos Méndez', community: 'Erquis', code: 'PROD-LR-001', route: 'San Lorenzo Norte', phone: '729 1101' },
    { name: 'María Elena Flores', community: 'Canasmoro', code: 'PROD-LR-002', route: 'San Lorenzo Norte', phone: '729 1102' },
    { name: 'Roberto Tolaba', community: 'Coimata', code: 'PROD-LR-003', route: 'Valle Coimata', phone: '729 1103' },
    { name: 'Lucía Aramayo', community: 'Tomatitas', code: 'PROD-LR-004', route: 'San Lorenzo Norte', phone: '729 1104' },
    { name: 'Pedro Pablo Gareca', community: 'Rancho Norte', code: 'PROD-LR-005', route: 'Valle Coimata', phone: '729 1105' },
    { name: 'Carmen Rosa Vaca', community: 'Tolomosa', code: 'PROD-LR-006', route: 'Cercado Rural', phone: '729 1106' }
  ];
  const fallbackRecallCards = [
    { category: 'Cadena de frío', question: 'Recibes un bidón y el termómetro marca 8.6 °C. ¿Qué haces antes de aceptar la leche?', answer: 'Registra la temperatura, separa el lote para revisión y confirma el procedimiento del centro. En esta simulación, por encima de 8 °C se marca como observada; los umbrales deben validarse con el reglamento local.' },
    { category: 'Prueba de alcohol', question: 'La prueba de alcohol no pasa. ¿Cómo evitas mezclar esta leche con el resto?', answer: 'Identifica el lote, regístralo como rechazado, anota el resultado de la prueba e informa al responsable de calidad antes de continuar.' },
    { category: 'Registro y trazabilidad', question: 'No hay señal en la comunidad y necesitas registrar una entrega. ¿Qué datos dejarías anotados?', answer: 'Productor, comunidad, jornada, litros, hora, código de lote y control de calidad. El registro queda guardado en este equipo para consultarlo más tarde.' }
  ];
  const recallCards = recallModule?.cards || fallbackRecallCards;

  let records = loadRecords();
  let producers = loadProducers();
  let uiState = stateModule?.initialState || { view: 'inicio', query: '', status: 'Todas', route: 'Todas' };
  let activeView = uiState.view;
  let statusFilter = uiState.status;
  let routeFilter = uiState.route;
  let query = uiState.query;
  let isOnline = false;
  let recallIndex = 0;
  let recallAnswer = '';
  let recallRevealed = false;
  let recallHistory = loadHistory();
  let toastTimer;

  const content = document.getElementById('page-content');
  const dialogRoot = document.getElementById('dialog-root');
  const toastEl = document.getElementById('toast');

  function dispatchState(event) {
    if (stateModule) uiState = stateModule.reduce(uiState, event);
    else if (event.type === 'view') uiState = { ...uiState, view: event.value, query: '', status: 'Todas', route: 'Todas' };
    else if (event.type === 'query') uiState = { ...uiState, query: event.value };
    else if (event.type === 'status') uiState = { ...uiState, status: event.value };
    else if (event.type === 'route') uiState = { ...uiState, route: event.value };
    activeView = uiState.view;
    statusFilter = uiState.status;
    routeFilter = uiState.route;
    query = uiState.query;
  }

  function loadRecords() {
    if (storageModule) return storageModule.loadCollection(STORAGE_KEY, demoRecords);
    try {
      const stored = JSON.parse(localStorage.getItem(STORAGE_KEY));
      if (Array.isArray(stored)) return stored;
    } catch (_) { /* Start again with safe demonstration data. */ }
    localStorage.setItem(STORAGE_KEY, JSON.stringify(demoRecords));
    return demoRecords.slice();
  }

  function loadProducers() {
    if (storageModule) return storageModule.loadCollection(`${STORAGE_KEY}-producers`, demoProducers);
    try {
      const stored = JSON.parse(localStorage.getItem(`${STORAGE_KEY}-producers`));
      if (Array.isArray(stored)) return stored;
    } catch (_) { /* Fall back to the built-in demonstration roster. */ }
    return demoProducers.slice();
  }

  function loadHistory() {
    if (storageModule) return storageModule.loadHistory(`${STORAGE_KEY}-recall`);
    try { return JSON.parse(localStorage.getItem(`${STORAGE_KEY}-recall`)) || []; }
    catch (_) { return []; }
  }

  function saveRecords() {
    if (storageModule) storageModule.saveCollection(STORAGE_KEY, records);
    else localStorage.setItem(STORAGE_KEY, JSON.stringify(records));
    updateNavCount();
  }

  function updateNavCount() {
    document.getElementById('nav-delivery-count').textContent = records.length;
  }

  function escapeHtml(value = '') {
    if (uiModule) return uiModule.escapeHtml(value);
    return String(value).replace(/[&<>"']/g, (char) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[char]);
  }

  function initials(name) {
    if (uiModule) return uiModule.initials(name);
    return name.split(/\s+/).slice(0, 2).map((part) => part[0] || '').join('').toUpperCase();
  }

  function statusClass(status) {
    if (uiModule) return uiModule.statusClass(status);
    return `status-${status.toLowerCase()}`;
  }

  function statusPill(status) {
    if (uiModule) return uiModule.statusPill(status);
    return `<span class="status-pill ${statusClass(status)}">${escapeHtml(status)}</span>`;
  }

  function pageHeading(kicker, title, subtitle, action = '') {
    if (uiModule) return uiModule.pageHeading(kicker, title, subtitle, action);
    return `<div class="page-heading"><div class="heading-copy"><p class="page-kicker">${kicker}</p><h1>${title}</h1><p class="page-subtitle">${subtitle}</p></div>${action}</div>`;
  }

  function render() {
    document.title = `LactoRuta Tarija · ${viewName(activeView)}`;
    document.querySelectorAll('[data-view]').forEach((button) => button.classList.toggle('active', button.dataset.view === activeView));
    if (activeView === 'inicio') content.innerHTML = renderDashboard();
    if (activeView === 'entregas') content.innerHTML = renderDeliveries();
    if (activeView === 'productores') content.innerHTML = renderProducers();
    if (activeView === 'calidad') content.innerHTML = renderRecall();
    updateNavCount();
  }

  function viewName(view) {
    return ({ inicio: 'Inicio', entregas: 'Entregas', productores: 'Productores', calidad: 'Calidad' })[view] || 'Inicio';
  }

  function renderDashboard() {
    const liters = records.reduce((sum, record) => sum + Number(record.liters), 0);
    const accepted = records.filter((record) => record.status === 'Aceptada').length;
    const observed = records.filter((record) => record.status === 'Observada').length;
    const recent = [...records].sort((a, b) => b.time.localeCompare(a.time)).slice(0, 4);
    return `${pageHeading(`${escapeHtml(weekdayLabel)} · ${escapeHtml(dateLabel)}`, 'Hola, Carlos', 'Revisa la jornada y registra cada entrega al momento.')}
      <section class="hero-panel"><div class="hero-content"><p class="hero-kicker"><span class="live-dot"></span>JORNADA ABIERTA · SAN LORENZO NORTE</p><h2>Tu recorrido está listo para continuar</h2><p>Deja cada entrega registrada aquí. Si no hay señal, los datos siguen guardados en este equipo y puedes consultarlos cuando quieras.</p><p class="demo-disclaimer">Datos de demostración · No son registros reales de campo.</p></div><div class="hero-actions"><button class="primary-button" data-action="new-record"><span class="button-icon">＋</span> Registrar entrega</button></div></section>
      <section class="stat-grid" aria-label="Resumen de jornada">
        ${statCard('Leche registrada', `${liters.toFixed(1)} L`, 'Suma de la jornada actual', '◌')}
        ${statCard('Entregas', records.length, 'En este dispositivo', '◉')}
        ${statCard('Aceptadas', accepted, `${observed} para revisar`, '✓')}
        ${statCard('Pendientes de envío', records.length, 'Se mantienen en el equipo', '⌁')}
      </section>
      <section class="dashboard-grid"><article class="panel"><div class="panel-header"><h3>Entregas recientes</h3><button class="text-button" data-view="entregas">Ver todas →</button></div><div class="delivery-list">${recent.length ? recent.map(dashboardRow).join('') : emptyInline()}</div></article>
      <aside class="panel"><div class="panel-header"><h3>Verificación de calidad</h3><span class="quality-icon">✳</span></div><div class="quality-callout"><div class="quality-top"><span class="quality-icon">✳</span><span><strong>Repasa antes de recibir</strong><small>Ejercicios breves de campo</small></span></div><p>Recuerda qué revisar ante cambios de temperatura, prueba de alcohol u otras observaciones.</p><button class="secondary-button" data-view="calidad">Practicar ahora <span>→</span></button></div><div class="cold-chain"><span class="cold-icon">❄</span><span><strong>Un registro claro ayuda a cuidar la calidad</strong><p>Anota la temperatura observada y sigue el protocolo de tu centro.</p></span></div></aside></section>`;
  }

  function statCard(label, value, foot, icon) {
    if (uiModule) return uiModule.statCard(label, value, foot, icon);
    return `<article class="stat-card"><div class="stat-top"><span>${label}</span><span class="stat-icon">${icon}</span></div><p class="stat-value">${value}</p><p class="stat-foot">${foot}</p></article>`;
  }

  function dashboardRow(record) {
    if (uiModule) return uiModule.dashboardRow(record);
    return `<div class="delivery-row"><div class="delivery-person"><span class="person-avatar">${initials(record.producer)}</span><span><strong>${escapeHtml(record.producer)}</strong><small>${escapeHtml(record.community)} · ${record.time}</small></span></div><span class="table-secondary">${escapeHtml(record.lot)}</span><span class="table-primary">${Number(record.liters).toFixed(1)} L</span>${statusPill(record.status)}</div>`;
  }

  function emptyInline() {
    return '<div class="empty-state"><strong>Aún no hay entregas</strong>Registra la primera entrega de esta jornada.</div>';
  }

  function renderDeliveries() {
    const filtered = (stateModule
      ? stateModule.filterDeliveries(records, { status: statusFilter, route: routeFilter, query })
      : records.filter((record) => (statusFilter === 'Todas' || record.status === statusFilter) && `${record.producer} ${record.community} ${record.route} ${record.lot}`.toLowerCase().includes(query.toLowerCase())))
      .sort((a, b) => b.time.localeCompare(a.time));
    const action = '<button class="primary-button" data-action="new-record"><span class="button-icon">＋</span> Registrar entrega</button>';
    const options = ['Todas', 'Aceptada', 'Observada', 'Rechazada'].map((status) => `<option ${statusFilter === status ? 'selected' : ''}>${status}</option>`).join('');
    const routes = ['Todas', ...new Set(records.map((record) => record.route))];
    const routeOptions = routes.map((route) => `<option ${routeFilter === route ? 'selected' : ''}>${escapeHtml(route)}</option>`).join('');
    return `${pageHeading('CONTROL DE JORNADA', 'Entregas de leche', 'Busca por productor o comunidad y revisa el estado de cada lote.', action)}
      <div class="list-toolbar"><label class="search-wrap"><span>⌕</span><input class="search-input" id="delivery-search" type="search" placeholder="Buscar productor, comunidad o código de lote" value="${escapeHtml(query)}" aria-label="Buscar entregas"></label><select class="field-control filter-select" id="status-filter" aria-label="Filtrar por estado">${options}</select><select class="field-control filter-select" id="route-filter" aria-label="Filtrar por ruta">${routeOptions}</select></div>
      <p class="list-summary">${filtered.length} ${filtered.length === 1 ? 'entrega encontrada' : 'entregas encontradas'} · Los cambios se guardan en este equipo</p>
      <section class="panel records-panel"><div class="records-head"><span>PRODUCTOR / LOTE</span><span>COMUNIDAD · HORA</span><span>LITROS</span><span>ESTADO</span><span></span></div>${filtered.length ? filtered.map(recordRow).join('') : '<div class="empty-state"><strong>No hay resultados</strong>Prueba otro nombre o cambia el filtro.</div>'}</section>
      <p class="version-note">Los datos iniciales están marcados como demostración. El estado de calidad describe la leche; los cambios de esta simulación se conservan solo en este navegador.</p>`;
  }

  function recordRow(record) {
    if (uiModule) return uiModule.deliveryRow(record);
    return `<div class="record-item"><div class="delivery-person"><span class="person-avatar">${initials(record.producer)}</span><span><strong>${escapeHtml(record.producer)}</strong><small>${escapeHtml(record.lot)} · ${record.demo ? 'Muestra' : 'Registro local'}</small><span class="mobile-record-meta">${escapeHtml(record.community)} · ${record.time}</span></span></div><span class="record-date"><span class="table-primary">${escapeHtml(record.community)}</span><span class="table-secondary">Hoy · ${record.time}</span></span><span class="record-liters table-primary">${Number(record.liters).toFixed(1)} L</span>${statusPill(record.status)}<span class="row-actions"><button class="icon-button" data-action="edit-record" data-id="${record.id}" title="Editar entrega" aria-label="Editar entrega de ${escapeHtml(record.producer)}">✎</button><button class="icon-button" data-action="delete-record" data-id="${record.id}" title="Eliminar entrega" aria-label="Eliminar entrega de ${escapeHtml(record.producer)}">⌫</button></span></div>`;
  }

  function renderProducers() {
    const list = stateModule ? stateModule.filterProducers(producers, query) : producers.filter((producer) => `${producer.name} ${producer.community} ${producer.code} ${producer.route}`.toLowerCase().includes(query.toLowerCase()));
    const action = '<button class="primary-button" data-action="new-producer"><span class="button-icon">＋</span> Agregar productor</button>';
    return `${pageHeading('PERSONAS Y COMUNIDADES', 'Productores', 'Encuentra a quién estás recibiendo y confirma su comunidad y ruta.', action)}
      <div class="list-toolbar"><label class="search-wrap"><span>⌕</span><input class="search-input" id="producer-search" type="search" placeholder="Buscar por nombre, comunidad o ruta" value="${escapeHtml(query)}" aria-label="Buscar productores"></label></div>
      <p class="list-summary">${list.length} productores · Datos ficticios y agregados en este navegador</p><section class="producer-grid">${list.length ? list.map((producer) => {
        const total = records.filter((record) => record.producer === producer.name).reduce((sum, record) => sum + Number(record.liters), 0);
        return uiModule ? uiModule.producerCard(producer, total) : `<article class="producer-card"><div class="producer-card-top"><span class="person-avatar">${initials(producer.name)}</span><span><h3>${escapeHtml(producer.name)}</h3><p class="producer-location">${escapeHtml(producer.community)} · ${escapeHtml(producer.route)}</p></span></div><div class="producer-meta"><span>${escapeHtml(producer.code)}</span><span><strong>${total.toFixed(1)} L</strong> registrados</span></div></article>`;
      }).join('') : '<div class="empty-state"><strong>No encontramos ese productor</strong>Prueba buscar por nombre, comunidad o ruta.</div>'}</section>`;
  }

  function renderRecall() {
    const card = recallCards[recallIndex];
    const progress = ((recallIndex + 1) / recallCards.length) * 100;
    const interaction = recallModule
      ? recallModule.renderInteraction({ card, answer: recallAnswer, revealed: recallRevealed, escapeHtml })
      : recallRevealed ? `<div class="answer-panel"><strong>Tu respuesta</strong><p>${escapeHtml(recallAnswer)}</p></div><div class="answer-panel"><strong>Respuesta de referencia</strong><p>${escapeHtml(card.answer)}</p></div><p class="rating-title">¿Cómo te fue al recordarlo?</p><div class="rating-buttons"><button class="rating-button" data-rating="Olvidado">Necesito repasar</button><button class="rating-button" data-rating="Bien">Lo recordé</button><button class="rating-button" data-rating="Fácil">Me resultó fácil</button></div>` : `<label class="field-label" for="recall-answer">Escribe o piensa tu respuesta antes de revelarla</label><textarea class="field-textarea" id="recall-answer" placeholder="¿Qué revisarías o registrarías?">${escapeHtml(recallAnswer)}</textarea><div class="recall-actions"><button class="primary-button" data-action="reveal-answer">Ver respuesta de referencia</button></div>`;
    const history = recallModule
      ? recallModule.renderHistory(recallHistory, escapeHtml)
      : recallHistory.length ? recallHistory.slice(-4).reverse().map((entry) => `<div class="history-item"><span>${escapeHtml(entry.category)}</span><strong>${escapeHtml(entry.rating)}</strong></div>`).join('') : '<div class="empty-state" style="padding: 17px 4px">Tus repasos aparecerán aquí.</div>';
    return `${pageHeading('APRENDIZAJE EN CAMPO', 'Verificación de calidad', 'Practica una situación a la vez. Primero recuerda; luego compara con la guía.')}
      <section class="recall-layout"><article class="panel recall-card"><div class="recall-card-top"><span class="recall-badge">${escapeHtml(card.category)}</span><span class="recall-count">Situación ${recallIndex + 1} de ${recallCards.length}</span></div><div class="progress-track"><span style="width:${progress}%"></span></div><p class="recall-label">SITUACIÓN DE RECEPCIÓN</p><h2 class="recall-question">${escapeHtml(card.question)}</h2><p class="recall-hint">Tómate un momento para responder con tus palabras. No se evalúa al operario: es un recordatorio rápido para trabajar con más confianza.</p>${interaction}</article>
      <aside class="panel recall-side"><h3>Repaso de la jornada</h3><p>Estas tarjetas ayudan a recordar pasos de recepción. Sigue siempre el protocolo vigente de tu centro de acopio.</p><div class="recall-tip"><strong>Cómo funciona</strong><br>Piensa tu respuesta → revela la guía → autoevalúa cómo te fue. Tu respuesta queda en el historial de esta simulación.</div><h3 style="margin-top:20px">Actividad reciente</h3><div class="history-list">${history}</div></aside></section>
      <p class="version-note">Simulación educativa con criterios de ejemplo. Los límites de calidad requieren validación con el protocolo del centro y la normativa aplicable.</p>`;
  }

  function qualityStatus(temp, density, alcohol) {
    if (uiModule) return uiModule.qualityStatus(temp, density, alcohol);
    if (!alcohol || temp > 10) return 'Rechazada';
    if (temp > 8 || density < 1.028 || density > 1.033) return 'Observada';
    return 'Aceptada';
  }

  function nextLot() {
    const highest = records.reduce((max, record) => {
      const suffix = Number(record.lot.match(/-(\d+)$/)?.[1] || 0);
      return Math.max(max, suffix);
    }, 0);
    const number = highest + 1;
    return `LR-TJ-${String(number).padStart(3, '0')}`;
  }

  function openRecordForm(record = null) {
    const editing = Boolean(record);
    const producerOptions = producers.map((producer) => `<option ${record?.producer === producer.name ? 'selected' : ''}>${escapeHtml(producer.name)}</option>`).join('');
    const time = record?.time || new Intl.DateTimeFormat('es-BO', { hour: '2-digit', minute: '2-digit', hour12: false }).format(new Date());
    const fallbackFields = `<div class="form-field full"><label for="record-producer">Productor *</label><select class="field-control" id="record-producer" required><option value="" disabled ${editing ? '' : 'selected'}>Selecciona un productor</option>${producerOptions}</select><small>¿No aparece? Puedes agregarlo desde Productores.</small></div>
      <div class="form-field"><label for="record-liters">Litros recibidos *</label><input class="field-control" id="record-liters" type="number" inputmode="decimal" min="0.1" max="5000" step="0.1" placeholder="Ej. 45.5" value="${record ? Number(record.liters) : ''}" required></div>
      <div class="form-field"><label for="record-time">Hora de recepción</label><input class="field-control" id="record-time" type="time" value="${time}" required></div>
      <div class="form-field"><label for="record-temp">Temperatura (°C) *</label><input class="field-control" id="record-temp" type="number" inputmode="decimal" min="-2" max="45" step="0.1" value="${record ? record.temp : '4.2'}" required><small>Registra la lectura del termómetro.</small></div>
      <div class="form-field"><label for="record-density">Densidad *</label><input class="field-control" id="record-density" type="number" inputmode="decimal" min="1.015" max="1.045" step="0.001" value="${record ? record.density : '1.031'}" required></div>
      <div class="form-field full"><span class="field-label">Resultado de prueba de alcohol</span><label class="check-row"><input id="record-alcohol" type="checkbox" ${record?.alcohol !== false ? 'checked' : ''}><span>La prueba fue aprobada</span></label></div>
      <div class="form-field full"><label for="record-notes">Observación o motivo de rechazo</label><textarea class="field-textarea" style="min-height:66px" id="record-notes" placeholder="Anota algo que ayude a recordar esta entrega">${escapeHtml(record?.notes || '')}</textarea><small>Si el lote se rechaza, escribe el motivo para dejarlo registrado.</small></div>
      <div class="form-field full"><span class="field-label">Estado sugerido</span><div class="quality-preview" id="quality-preview">✓ <span>Lectura dentro de parámetros</span></div><small>La app propone una clasificación según los datos registrados; puedes confirmar el caso al guardar.</small><div id="quality-confirm-slot"></div></div>
      <div class="form-field full"><div class="form-error" id="form-error" role="alert"></div></div>`;
    const fields = uiModule ? uiModule.deliveryFormFields({ producerOptions, record, time }) : fallbackFields;
    dialogRoot.innerHTML = `<div class="modal-backdrop" data-action="backdrop"><section class="modal" role="dialog" aria-modal="true" aria-labelledby="record-modal-title"><div class="modal-header"><div><h2 id="record-modal-title">${editing ? 'Editar entrega' : 'Registrar entrega'}</h2><p>Completa lo esencial; puedes corregirlo antes de guardar.</p></div><button class="modal-close" type="button" data-action="close-dialog" aria-label="Cerrar">×</button></div><form id="record-form" novalidate><div class="form-grid">${fields}</div><div class="modal-footer"><button class="quiet-button" type="button" data-action="close-dialog">Cancelar</button><button class="primary-button" type="submit">${editing ? 'Guardar cambios' : 'Guardar entrega'}</button></div></form></section></div>`;
    const form = document.getElementById('record-form');
    const backdrop = dialogRoot.querySelector('.modal-backdrop');
    backdrop.addEventListener('click', (event) => { if (event.target === backdrop) closeDialog(); });
    form.addEventListener('input', (event) => {
      if (event.target.id === 'record-temp' || event.target.id === 'record-density') updateQualityPreview();
    });
    form.addEventListener('change', (event) => {
      if (event.target.id === 'record-alcohol') updateQualityPreview();
    });
    form.addEventListener('submit', (event) => {
      event.preventDefault();
      submitRecord(record?.id);
    });
    updateQualityPreview();
    document.getElementById('record-producer').focus();
  }

  function updateQualityPreview() {
    const temp = Number(document.getElementById('record-temp')?.value || 0);
    const density = Number(document.getElementById('record-density')?.value || 1.03);
    const alcohol = document.getElementById('record-alcohol')?.checked ?? true;
    const status = qualityStatus(temp, density, alcohol);
    const preview = document.getElementById('quality-preview');
    if (!preview) return;
    const details = {
      Aceptada: ['✓', 'Aceptada · lectura dentro de los rangos de ejemplo', ''],
      Observada: ['!', 'Observada · conviene revisar estos valores', 'warning'],
      Rechazada: ['!', 'Rechazada · separa el lote y sigue el protocolo', 'danger']
    }[status];
    preview.className = `quality-preview ${details[2]}`;
    preview.innerHTML = `${details[0]} <span>${details[1]}</span>`;
    const confirmSlot = document.getElementById('quality-confirm-slot');
    if (confirmSlot) {
      confirmSlot.innerHTML = status === 'Aceptada' ? '' : `<label class="check-row quality-confirm-row"><input id="quality-confirm" type="checkbox"><span>${status === 'Rechazada' ? 'Confirmo que separé este lote y registré el motivo del rechazo.' : 'Confirmo que registraré la observación y seguiré el protocolo del centro.'}</span></label>`;
    }
  }

  function submitRecord(editId) {
    const producerName = document.getElementById('record-producer').value;
    const litersRaw = document.getElementById('record-liters').value;
    const time = document.getElementById('record-time').value;
    const tempRaw = document.getElementById('record-temp').value;
    const densityRaw = document.getElementById('record-density').value;
    const error = document.getElementById('form-error');
    const liters = Number(litersRaw);
    const temp = Number(tempRaw);
    const density = Number(densityRaw);
    if (!producerName || !litersRaw || !time || !tempRaw || !densityRaw) { error.textContent = 'Completa los campos marcados para guardar.'; return; }
    if (!Number.isFinite(liters) || liters <= 0 || liters > 5000) { error.textContent = 'Ingresa una cantidad de litros mayor que 0 y menor o igual a 5000.'; return; }
    if (!Number.isFinite(temp) || temp < -2 || temp > 45) { error.textContent = 'La temperatura debe estar entre -2 y 45 °C.'; return; }
    if (!Number.isFinite(density) || density < 1.015 || density > 1.045) { error.textContent = 'La densidad debe estar entre 1.015 y 1.045.'; return; }
    const producer = producers.find((item) => item.name === producerName) || { name: producerName, community: 'Comunidad por completar', route: 'San Lorenzo Norte' };
    const alcohol = document.getElementById('record-alcohol').checked;
    const status = qualityStatus(temp, density, alcohol);
    const notes = document.getElementById('record-notes').value.trim();
    if (status !== 'Aceptada' && !document.getElementById('quality-confirm')?.checked) { error.textContent = 'Confirma la revisión de calidad antes de guardar.'; return; }
    if (status === 'Rechazada' && notes.length < 5) { error.textContent = 'Anota el motivo del rechazo para dejar un registro claro.'; return; }
    const saved = {
      id: editId || `local-${crypto.randomUUID?.() || Date.now()}`,
      producer: producer.name,
      community: producer.community,
      route: producer.route,
      liters,
      temp,
      density,
      alcohol,
      status,
      time,
      date: isoToday,
      lot: editId ? records.find((item) => item.id === editId).lot : nextLot(),
      notes: notes || (status === 'Aceptada' ? 'Recepción dentro de parámetros.' : 'Revisar protocolo de calidad.'),
      demo: false
    };
    if (editId) records = storageModule ? storageModule.update(records, editId, saved) : records.map((item) => item.id === editId ? saved : item);
    else records = storageModule ? storageModule.create(records, saved) : [...records, saved];
    saveRecords();
    closeDialog();
    render();
    showToast(status === 'Aceptada' ? 'Entrega guardada en este equipo.' : `Entrega guardada como ${status.toLowerCase()}. Revisa el protocolo del centro.`);
  }

  function closeDialog() {
    dialogRoot.innerHTML = '';
  }

  function openProducerForm() {
    dialogRoot.innerHTML = `<div class="modal-backdrop" data-action="backdrop"><section class="modal modal-small" role="dialog" aria-modal="true" aria-labelledby="producer-modal-title"><div class="modal-header"><div><h2 id="producer-modal-title">Agregar productor</h2><p>Guarda sus datos para encontrarlo al recibir su próxima entrega.</p></div><button class="modal-close" type="button" data-action="close-dialog" aria-label="Cerrar">×</button></div>
      <form id="producer-form" novalidate><div class="form-grid"><div class="form-field full"><label for="producer-name">Nombre completo *</label><input class="field-control" id="producer-name" autocomplete="name" placeholder="Ej. Rosaura Gutiérrez" required></div><div class="form-field full"><label for="producer-community">Comunidad *</label><input class="field-control" id="producer-community" placeholder="Ej. Erquis" required></div><div class="form-field full"><label for="producer-route">Ruta asignada</label><select class="field-control" id="producer-route"><option>San Lorenzo Norte</option><option>Valle Coimata</option><option>Cercado Rural</option></select></div><div class="form-field full"><label for="producer-phone">Teléfono <span style="font-weight:400;color:#8a968e">(opcional)</span></label><input class="field-control" id="producer-phone" type="tel" autocomplete="tel" placeholder="729 1100"></div><div class="form-field full"><div class="form-error" id="producer-error" role="alert"></div></div></div><div class="modal-footer"><button class="quiet-button" type="button" data-action="close-dialog">Cancelar</button><button class="primary-button" type="submit">Guardar productor</button></div></form></section></div>`;
    const form = document.getElementById('producer-form');
    form.addEventListener('submit', (event) => {
      event.preventDefault();
      const name = document.getElementById('producer-name').value.trim();
      const community = document.getElementById('producer-community').value.trim();
      if (name.length < 3 || !community) {
        document.getElementById('producer-error').textContent = 'Ingresa el nombre y la comunidad para continuar.';
        return;
      }
      if (producers.some((producer) => producer.name.toLocaleLowerCase() === name.toLocaleLowerCase())) {
        document.getElementById('producer-error').textContent = 'Ya existe una persona con ese nombre.';
        return;
      }
      producers = storageModule ? storageModule.create(producers, {
        name,
        community,
        route: document.getElementById('producer-route').value,
        phone: document.getElementById('producer-phone').value.trim(),
        code: `PROD-LR-${String(producers.length + 1).padStart(3, '0')}`
      }) : [...producers, {
        name,
        community,
        route: document.getElementById('producer-route').value,
        phone: document.getElementById('producer-phone').value.trim(),
        code: `PROD-LR-${String(producers.length + 1).padStart(3, '0')}`
      }];
      if (storageModule) storageModule.saveCollection(`${STORAGE_KEY}-producers`, producers);
      else localStorage.setItem(`${STORAGE_KEY}-producers`, JSON.stringify(producers));
      closeDialog(); dispatchState({ type: 'query', value: '' }); render(); showToast('Productor agregado a este equipo.');
    });
    document.getElementById('producer-name').focus();
  }

  function confirmDelete(record) {
    dialogRoot.innerHTML = `<div class="modal-backdrop" data-action="backdrop"><section class="modal modal-small" role="dialog" aria-modal="true" aria-labelledby="delete-title"><div class="modal-header"><span class="quality-icon" style="color:var(--red);background:var(--red-bg)">!</span><div><h2 id="delete-title">¿Eliminar esta entrega?</h2><p>Esta acción se aplica solo a la copia de demostración en este navegador.</p></div></div><p class="confirm-copy">Se eliminarán <strong>${escapeHtml(record.lot)}</strong> de ${escapeHtml(record.producer)} (${Number(record.liters).toFixed(1)} L). Los datos de muestra pueden volver al limpiar el almacenamiento del navegador.</p><div class="modal-footer"><button class="quiet-button" data-action="close-dialog">Cancelar</button><button class="danger-button" data-action="confirm-delete" data-id="${record.id}">Eliminar entrega</button></div></section></div>`;
  }

  function showToast(message) {
    toastEl.textContent = message;
    toastEl.classList.add('show');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toastEl.classList.remove('show'), 3200);
  }

  function setConnection() {
    isOnline = !isOnline;
    localStorage.setItem(CONNECTION_KEY, isOnline ? 'online' : 'offline');
    document.getElementById('connection-label').textContent = isOnline ? 'Con señal · guardado local' : 'Sin conexión · guardado local';
    showToast(isOnline ? 'Simulación: hay señal. Los datos siguen guardándose en este equipo.' : 'Simulación: sin señal. Puedes seguir trabajando.');
  }

  function saveRating(rating) {
    recallHistory = recallModule
      ? recallModule.recordRating(`${STORAGE_KEY}-recall`, recallHistory, recallCards[recallIndex], rating)
      : [...recallHistory, { category: recallCards[recallIndex].category, rating, date: new Date().toISOString() }];
    if (!recallModule) localStorage.setItem(`${STORAGE_KEY}-recall`, JSON.stringify(recallHistory));
    if (recallIndex < recallCards.length - 1) recallIndex += 1;
    else recallIndex = 0;
    recallAnswer = '';
    recallRevealed = false;
    render();
    showToast('Autoevaluación guardada en esta simulación.');
  }

  document.addEventListener('click', (event) => {
    const viewButton = event.target.closest('[data-view]');
    if (viewButton) {
      dispatchState({ type: 'view', value: viewButton.dataset.view });
      render();
      content.focus({ preventScroll: true });
      window.scrollTo({ top: 0, behavior: 'smooth' });
      return;
    }
    const actionButton = event.target.closest('[data-action]');
    if (!actionButton) return;
    const { action, id, rating } = actionButton.dataset;
    if (action === 'backdrop' && event.target === actionButton) closeDialog();
    if (action === 'new-record') openRecordForm();
    if (action === 'new-producer') openProducerForm();
    if (action === 'edit-record') openRecordForm(records.find((record) => record.id === id));
    if (action === 'delete-record') confirmDelete(records.find((record) => record.id === id));
    if (action === 'close-dialog') closeDialog();
    if (action === 'confirm-delete') {
      records = storageModule ? storageModule.remove(records, id) : records.filter((record) => record.id !== id);
      saveRecords(); closeDialog(); render(); showToast('Entrega eliminada de esta simulación.');
    }
    if (action === 'reveal-answer') {
      const answer = document.getElementById('recall-answer')?.value.trim() || '';
      if (answer.length < 3) { showToast('Escribe primero una idea breve o piensa tu respuesta antes de revelarla.'); return; }
      recallAnswer = answer; recallRevealed = true; render();
    }
    if (rating) saveRating(rating);
  });

  document.addEventListener('input', (event) => {
    if (event.target.id === 'delivery-search' || event.target.id === 'producer-search') {
      dispatchState({ type: 'query', value: event.target.value });
      const id = event.target.id;
      const start = event.target.selectionStart;
      render();
      const replacement = document.getElementById(id);
      replacement?.focus(); replacement?.setSelectionRange(start, start);
    }
    if (event.target.id === 'recall-answer') recallAnswer = event.target.value;
  });

  document.addEventListener('change', (event) => {
    if (event.target.id === 'status-filter') { dispatchState({ type: 'status', value: event.target.value }); render(); }
    if (event.target.id === 'route-filter') { dispatchState({ type: 'route', value: event.target.value }); render(); }
  });

  document.getElementById('connection-toggle').addEventListener('click', setConnection);
  document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape' && dialogRoot.firstElementChild) closeDialog();
  });
  const storedConnection = localStorage.getItem(CONNECTION_KEY);
  isOnline = storedConnection === 'online';
  document.getElementById('connection-label').textContent = isOnline ? 'Con señal · guardado local' : 'Sin conexión · guardado local';
  render();
})();
