/**
 * 日期区间天数计算（供 v-form-render 表单自定义事件调用）
 *
 * 背景：请假表单（sys_form.form_id = 3935）中「请假日期」日期范围控件的 onChange 事件写的是
 *   var dateTime = this.getWidgetRef('days');
 *   dateTime.setValue(window.calculateDateInterval(value) + 1);
 *   dateTime.setDisabled(true);
 * 该事件在 vform 渲染器内部通过动态函数执行，作用域取的是 window，
 * 因此必须把 calculateDateInterval 挂到 window 上，否则点选日期后浏览器会报
 * “window.calculateDateInterval is not a function”，天数不会自动计算。
 *
 * 取值约定：返回值是「结束日期 - 开始日期」的整天差（不含首日），
 * 调用方再 +1 即得到含首尾的自然天数：
 *   2026-12-01 ~ 2026-12-01 → 0 + 1 = 1 天
 *   2026-12-01 ~ 2026-12-03 → 2 + 1 = 3 天
 */

const MS_PER_DAY = 24 * 60 * 60 * 1000

/**
 * 把任意日期入参归一化成「当天 0 点」的本地 Date，非法入参返回 null
 * 支持：Date 对象、时间戳、"yyyy-MM-dd"、"yyyy/MM/dd"、"yyyy.MM.dd"、
 *      "yyyy-MM-dd HH:mm:ss"、ISO 字符串
 * @param {*} input
 * @returns {Date|null}
 */
export function toDateOnly(input) {
  if (input === null || input === undefined || input === '') {
    return null
  }

  // Date 对象：只取年月日，避免时分秒影响天数差
  if (input instanceof Date) {
    if (isNaN(input.getTime())) return null
    return new Date(input.getFullYear(), input.getMonth(), input.getDate())
  }

  // 时间戳（秒或毫秒）
  if (typeof input === 'number' && isFinite(input)) {
    const ms = input < 1e12 ? input * 1000 : input
    const d = new Date(ms)
    if (isNaN(d.getTime())) return null
    return new Date(d.getFullYear(), d.getMonth(), d.getDate())
  }

  if (typeof input === 'string') {
    const text = input.trim()
    if (!text) return null

    // 优先按 yyyy-MM-dd / yyyy/MM/dd / yyyy.MM.dd 解析，规避 Safari 对 "-" 分隔的兼容问题
    const matched = text.match(/^(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})/)
    if (matched) {
      const year = parseInt(matched[1], 10)
      const month = parseInt(matched[2], 10)
      const day = parseInt(matched[3], 10)
      // 校验溢出值（如 2026-02-31），防止 Date 自动进位后算错天数
      if (month < 1 || month > 12 || day < 1 || day > 31) return null
      const d = new Date(year, month - 1, day)
      if (d.getFullYear() !== year || d.getMonth() !== month - 1 || d.getDate() !== day) {
        return null
      }
      return d
    }

    // 其余交给原生解析（ISO 等），解析失败即视为非法
    const fallback = new Date(text.replace(/-/g, '/').replace('T', ' ').replace(/\.\d{3}/, ''))
    if (isNaN(fallback.getTime())) return null
    return new Date(fallback.getFullYear(), fallback.getMonth(), fallback.getDate())
  }

  return null
}

/**
 * 兼容多种入参形式，取出 [开始, 结束]
 * 1. 数组：['2026-12-01', '2026-12-03']（date-range 控件默认值）
 * 2. 对象：{ start, end } / { startDate, endDate } / { begin, finish }
 * 3. 字符串：'2026-12-01 ~ 2026-12-03'、'2026-12-01 至 2026-12-03'
 * 4. 两个独立入参：calculateDateInterval('2026-12-01', '2026-12-03')
 * @param {*} value
 * @param {*} endValue
 * @returns {Array} [Date|null, Date|null]
 */
function resolveRange(value, endValue) {
  if (Array.isArray(value)) {
    return [toDateOnly(value[0]), toDateOnly(value[1])]
  }

  if (endValue !== undefined) {
    return [toDateOnly(value), toDateOnly(endValue)]
  }

  if (value && typeof value === 'object' && !(value instanceof Date)) {
    return [
      toDateOnly(value.start || value.startDate || value.begin || value.from),
      toDateOnly(value.end || value.endDate || value.finish || value.to)
    ]
  }

  if (typeof value === 'string') {
    const parts = value.split(/\s*(?:~|～|至|到|—|--)\s*/)
    if (parts.length >= 2) {
      return [toDateOnly(parts[0]), toDateOnly(parts[1])]
    }
  }

  return [null, null]
}

/**
 * 计算两个日期之间的整天数差（结束 - 开始，不含首日）
 * 用 UTC 毫秒做差值，规避夏令时/时区导致的 0.958 天之类小数误差；
 * 结束早于开始、入参非法时统一返回 0（调用方 +1 后为 1 天，不会出现负数）。
 * @param {*} value 日期区间（数组/对象/字符串）
 * @param {*} endValue 结束日期（可选，传两个独立参数时使用）
 * @returns {number} 非负整数
 */
export function calculateDateInterval(value, endValue) {
  const [start, end] = resolveRange(value, endValue)
  if (!start || !end) {
    return 0
  }

  const startMs = Date.UTC(start.getFullYear(), start.getMonth(), start.getDate())
  const endMs = Date.UTC(end.getFullYear(), end.getMonth(), end.getDate())
  const diff = Math.round((endMs - startMs) / MS_PER_DAY)

  return diff > 0 ? diff : 0
}

/**
 * 含首尾的自然天数（等价于表单里 calculateDateInterval(value) + 1），
 * 供其他业务代码直接使用，避免各处再手写 +1
 * @param {*} value
 * @param {*} endValue
 * @returns {number}
 */
export function calculateInclusiveDays(value, endValue) {
  const [start, end] = resolveRange(value, endValue)
  if (!start || !end) return 0
  return calculateDateInterval(value, endValue) + 1
}

/**
 * 把 calculateDateInterval 注册为全局函数，供表单自定义事件（window.xxx）调用
 * @param {Object} target 默认为 window，测试时可传入自定义对象
 */
export function installDateIntervalGlobals(target) {
  const host = target || (typeof window !== 'undefined' ? window : null)
  if (!host) return

  host.calculateDateInterval = calculateDateInterval
  host.calculateInclusiveDays = calculateInclusiveDays
}

export default calculateDateInterval
