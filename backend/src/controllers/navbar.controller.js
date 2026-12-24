const pool = require('../config/database');

const ALLOWED_DESTINATIONS = [
  'chats',
  'calls',
  'contacts',
  'settings',
  'groups',
  'status',
  'communities',
  'discover',
  'wallet',
  'help_support',
  'games',
];

const ALLOWED_ICONS = [
  'chat',
  'call',
  'contacts',
  'settings',
  'groups',
  'status',
  'communities',
  'discover',
  'wallet',
  'help',
  'games',
];

async function fetchOrderedItems(onlyEnabled = false) {
  const sql = onlyEnabled
    ? `SELECT id, nav_key, label, icon, destination, is_enabled, display_order, is_system, created_at, updated_at
       FROM navbar_items
       WHERE is_enabled = 1
       ORDER BY display_order ASC, id ASC`
    : `SELECT id, nav_key, label, icon, destination, is_enabled, display_order, is_system, created_at, updated_at
       FROM navbar_items
       ORDER BY display_order ASC, id ASC`;
  const [rows] = await pool.query(sql);
  return rows.map((r) => ({
    ...r,
    is_enabled: Boolean(r.is_enabled),
    is_system: Boolean(r.is_system),
  }));
}

async function emitNavbarUpdated(req) {
  try {
    const io = req.app.get('io');
    if (io) {
      const enabledItems = await fetchOrderedItems(true);
      io.emit('navbar:updated', { items: enabledItems, updatedAt: new Date().toISOString() });
    }
  } catch (err) {
    console.error('[Navbar Socket Emit Error]', err.message);
  }
}

exports.getPublicConfig = async (req, res, next) => {
  try {
    const items = await fetchOrderedItems(true);
    return res.status(200).json({
      success: true,
      data: { items },
    });
  } catch (err) {
    next(err);
  }
};

exports.getAdminItems = async (req, res, next) => {
  try {
    const items = await fetchOrderedItems(false);
    return res.status(200).json({
      success: true,
      data: {
        items,
        allowedDestinations: ALLOWED_DESTINATIONS,
        allowedIcons: ALLOWED_ICONS,
      },
    });
  } catch (err) {
    next(err);
  }
};

exports.createItem = async (req, res, next) => {
  try {
    const {
      nav_key,
      label,
      icon = 'chat',
      destination,
      is_enabled = true,
      display_order,
    } = req.body || {};

    const cleanKey = String(nav_key || '').trim().toLowerCase().replace(/[^a-z0-9_]/g, '_');
    const cleanLabel = String(label || '').trim();
    const cleanDest = String(destination || '').trim().toLowerCase();
    const cleanIcon = ALLOWED_ICONS.includes(String(icon).toLowerCase())
      ? String(icon).toLowerCase()
      : 'chat';

    if (!cleanKey || cleanKey.length < 2) {
      return res.status(400).json({
        success: false,
        message: 'A valid unique navigation key is required (min 2 characters).',
      });
    }
    if (!cleanLabel) {
      return res.status(400).json({
        success: false,
        message: 'Navigation label is required.',
      });
    }
    if (!ALLOWED_DESTINATIONS.includes(cleanDest)) {
      return res.status(400).json({
        success: false,
        message: `Invalid destination "${cleanDest}". Must be one of: ${ALLOWED_DESTINATIONS.join(', ')}`,
      });
    }

    const [existing] = await pool.query('SELECT id FROM navbar_items WHERE nav_key = ?', [cleanKey]);
    if (existing.length > 0) {
      return res.status(409).json({
        success: false,
        message: `A navigation item with key "${cleanKey}" already exists.`,
      });
    }

    let order = Number.isInteger(Number(display_order)) ? Number(display_order) : null;
    if (order === null) {
      const [maxRows] = await pool.query('SELECT COALESCE(MAX(display_order), -1) AS maxOrder FROM navbar_items');
      order = Number(maxRows[0].maxOrder) + 1;
    }

    const [result] = await pool.query(
      `INSERT INTO navbar_items (nav_key, label, icon, destination, is_enabled, display_order, is_system)
       VALUES (?, ?, ?, ?, ?, ?, 0)`,
      [cleanKey, cleanLabel, cleanIcon, cleanDest, is_enabled ? 1 : 0, order]
    );

    const [createdRows] = await pool.query('SELECT * FROM navbar_items WHERE id = ?', [result.insertId]);
    await emitNavbarUpdated(req);

    return res.status(201).json({
      success: true,
      message: 'Navigation item created successfully.',
      data: {
        item: {
          ...createdRows[0],
          is_enabled: Boolean(createdRows[0].is_enabled),
          is_system: Boolean(createdRows[0].is_system),
        },
      },
    });
  } catch (err) {
    next(err);
  }
};

exports.updateItem = async (req, res, next) => {
  try {
    const id = Number(req.params.id);
    if (!id) {
      return res.status(400).json({ success: false, message: 'Invalid item ID.' });
    }

    const [rows] = await pool.query('SELECT * FROM navbar_items WHERE id = ?', [id]);
    if (rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Navigation item not found.' });
    }
    const existing = rows[0];

    const label = req.body.label !== undefined ? String(req.body.label).trim() : existing.label;
    const icon = req.body.icon !== undefined ? String(req.body.icon).toLowerCase() : existing.icon;
    const destination = req.body.destination !== undefined
      ? String(req.body.destination).trim().toLowerCase()
      : existing.destination;
    const is_enabled = req.body.is_enabled !== undefined ? (req.body.is_enabled ? 1 : 0) : existing.is_enabled;
    const display_order = req.body.display_order !== undefined
      ? Number(req.body.display_order)
      : existing.display_order;

    if (!label) {
      return res.status(400).json({ success: false, message: 'Navigation label cannot be empty.' });
    }
    if (!ALLOWED_DESTINATIONS.includes(destination)) {
      return res.status(400).json({
        success: false,
        message: `Invalid destination "${destination}".`,
      });
    }
    const safeIcon = ALLOWED_ICONS.includes(icon) ? icon : existing.icon;

    await pool.query(
      `UPDATE navbar_items
       SET label = ?, icon = ?, destination = ?, is_enabled = ?, display_order = ?
       WHERE id = ?`,
      [label, safeIcon, destination, is_enabled, Number.isFinite(display_order) ? display_order : existing.display_order, id]
    );

    const [updatedRows] = await pool.query('SELECT * FROM navbar_items WHERE id = ?', [id]);
    await emitNavbarUpdated(req);

    return res.status(200).json({
      success: true,
      message: 'Navigation item updated.',
      data: {
        item: {
          ...updatedRows[0],
          is_enabled: Boolean(updatedRows[0].is_enabled),
          is_system: Boolean(updatedRows[0].is_system),
        },
      },
    });
  } catch (err) {
    next(err);
  }
};

exports.reorderItems = async (req, res, next) => {
  const conn = await pool.getConnection();
  try {
    const order = Array.isArray(req.body?.order) ? req.body.order : [];
    if (order.length === 0) {
      conn.release();
      return res.status(400).json({ success: false, message: 'Order array is required.' });
    }

    await conn.beginTransaction();
    for (let i = 0; i < order.length; i++) {
      const entry = order[i];
      const itemId = typeof entry === 'object' ? Number(entry.id) : Number(entry);
      const disp = typeof entry === 'object' && Number.isFinite(Number(entry.display_order))
        ? Number(entry.display_order)
        : i;
      if (itemId) {
        await conn.query('UPDATE navbar_items SET display_order = ? WHERE id = ?', [disp, itemId]);
      }
    }
    await conn.commit();
    conn.release();

    const items = await fetchOrderedItems(false);
    await emitNavbarUpdated(req);

    return res.status(200).json({
      success: true,
      message: 'Navigation order updated and published.',
      data: { items },
    });
  } catch (err) {
    await conn.rollback();
    conn.release();
    next(err);
  }
};

exports.resetDefaults = async (req, res, next) => {
  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();
    await conn.query('DELETE FROM navbar_items');
    await conn.query(`
      INSERT INTO navbar_items (nav_key, label, icon, destination, is_enabled, display_order, is_system)
      VALUES
        ('chats', 'Chats', 'chat', 'chats', 1, 0, 1),
        ('calls', 'Calls', 'call', 'calls', 1, 1, 1),
        ('contacts', 'Contacts', 'contacts', 'contacts', 1, 2, 1),
        ('settings', 'Settings', 'settings', 'settings', 1, 3, 1)
    `);
    await conn.commit();
    conn.release();

    const items = await fetchOrderedItems(false);
    await emitNavbarUpdated(req);

    return res.status(200).json({
      success: true,
      message: 'Navbar reset to default items and published.',
      data: { items },
    });
  } catch (err) {
    await conn.rollback();
    conn.release();
    next(err);
  }
};

exports.publishConfig = async (req, res, next) => {
  try {
    await emitNavbarUpdated(req);
    const items = await fetchOrderedItems(false);
    return res.status(200).json({
      success: true,
      message: 'Navbar configuration published to all connected mobile apps.',
      data: { items },
    });
  } catch (err) {
    next(err);
  }
};

exports.deleteItem = async (req, res, next) => {
  try {
    const id = Number(req.params.id);
    if (!id) {
      return res.status(400).json({ success: false, message: 'Invalid item ID.' });
    }

    const [rows] = await pool.query('SELECT * FROM navbar_items WHERE id = ?', [id]);
    if (rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Navigation item not found.' });
    }
    if (rows[0].is_system) {
      return res.status(403).json({
        success: false,
        message: 'System navigation items cannot be deleted. You can disable them instead.',
      });
    }

    await pool.query('DELETE FROM navbar_items WHERE id = ?', [id]);
    await emitNavbarUpdated(req);

    return res.status(200).json({
      success: true,
      message: 'Navigation item deleted.',
    });
  } catch (err) {
    next(err);
  }
};
