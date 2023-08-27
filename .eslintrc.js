/* eslint-env node */

require('@withloue/eslint-config/load')

module.exports = {
  extends: '@withloue/eslint-config/react',
  rules: {
    'import/no-unused-modules': 'off'
  }
}
