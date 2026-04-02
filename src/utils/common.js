/**
 * 通用工具函数模块
 * @module utils/common
 */

/**
 * 从邮件地址中提取纯邮箱地址
 * 处理各种格式如 "Name <email@domain.com>" 或 "<email@domain.com>"
 * @param {string} addr - 原始邮件地址字符串
 * @returns {string} 纯邮箱地址
 */
export function extractEmail(addr) {
  const s = String(addr || '').trim();
  const m = s.match(/<([^>]+)>/);
  if (m) return m[1].trim();
  return s.split(/\s/)[0] || s;
}

/**
 * 生成指定长度的随机ID
 * @param {number} length - ID长度，默认为8
 * @returns {string} 随机生成的ID字符串
 */
export function generateRandomId(length = 8) {
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  let result = '';
  for (let i = 0; i < length; i++) {
    result += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return result;
}

/**
 * 规范化多级子域名参数
 * @param {unknown} levelsRaw
 * @param {unknown} labelLengthRaw
 * @returns {{ levels: number, labelLength: number }}
 */
export function normalizeSubdomainOptions(levelsRaw, labelLengthRaw) {
  const levels = Math.max(0, Math.min(4, Number(levelsRaw) || 0));
  const labelLength = Math.max(3, Math.min(16, Number(labelLengthRaw) || 6));
  return { levels, labelLength };
}

/**
 * 生成随机子域名前缀
 * @param {number} levels
 * @param {number} labelLength
 * @returns {string}
 */
export function generateSubdomainPrefix(levels = 0, labelLength = 6) {
  const normalizedLevels = Math.max(0, Math.min(4, Number(levels) || 0));
  const normalizedLabelLength = Math.max(3, Math.min(16, Number(labelLength) || 6));
  if (!normalizedLevels) return '';

  const labels = [];
  for (let i = 0; i < normalizedLevels; i++) {
    labels.push(generateRandomId(normalizedLabelLength));
  }
  return labels.join('.');
}

/**
 * 解析配置中的基础域名和预定义子域池
 * @param {object} env
 * @returns {string[]}
 */
export function resolveMailDomains(env = {}) {
  const baseDomains = String(env.MAIL_DOMAIN || 'temp.example.com')
    .split(/[,\s]+/)
    .map(item => item.trim().toLowerCase())
    .filter(Boolean);

  const subdomainEntries = String(env.MAIL_SUBDOMAIN_POOL || '')
    .split(/[,\n]+/)
    .map(item => item.trim().toLowerCase())
    .filter(Boolean);

  const domains = [...baseDomains];
  for (const baseDomain of baseDomains) {
    for (const entry of subdomainEntries) {
      if (entry === baseDomain || entry.endsWith(`.${baseDomain}`)) {
        domains.push(entry);
        continue;
      }
      domains.push(`${entry}.${baseDomain}`);
    }
  }

  return [...new Set(domains)].filter(Boolean);
}

/**
 * 验证邮箱地址格式
 * @param {string} email - 邮箱地址
 * @returns {boolean} 是否为有效的邮箱格式
 */
export function isValidEmail(email) {
  if (!email || typeof email !== 'string') return false;
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return emailRegex.test(email.trim());
}

/**
 * 计算文本的SHA-256哈希值并返回十六进制字符串
 * @param {string} text - 需要计算哈希的文本内容
 * @returns {Promise<string>} 十六进制格式的SHA-256哈希值
 */
export async function sha256Hex(text) {
  const enc = new TextEncoder();
  const data = enc.encode(String(text || ''));
  const digest = await crypto.subtle.digest('SHA-256', data);
  const bytes = new Uint8Array(digest);
  let out = '';
  for (let i = 0; i < bytes.length; i++) {
    out += bytes[i].toString(16).padStart(2, '0');
  }
  return out;
}

/**
 * 验证原始密码与哈希密码是否匹配
 * @param {string} rawPassword - 原始明文密码
 * @param {string} hashed - 已哈希的密码
 * @returns {Promise<boolean>} 验证结果，true表示密码匹配
 */
export async function verifyPassword(rawPassword, hashed) {
  if (!hashed) return false;
  try {
    const hex = (await sha256Hex(rawPassword)).toLowerCase();
    return hex === String(hashed || '').toLowerCase();
  } catch (_) {
    return false;
  }
}
