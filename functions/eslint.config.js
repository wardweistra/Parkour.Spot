const js = require("@eslint/js");
const google = require("eslint-config-google");
const globals = require("globals");

// eslint-config-google has no release for ESLint 10, which removed these two.
const googleRules = {...google.rules};
delete googleRules["require-jsdoc"];
delete googleRules["valid-jsdoc"];

module.exports = [
  js.configs.recommended,
  {
    languageOptions: {
      ecmaVersion: 2022,
      sourceType: "commonjs",
      globals: globals.node,
    },
    rules: {
      ...googleRules,
      "no-restricted-globals": ["error", "name", "length"],
      "no-unused-vars": ["error", {args: "none", caughtErrors: "none"}],
      "prefer-arrow-callback": "error",
      "quotes": ["error", "double", {allowTemplateLiterals: true}],
      // New in eslint:recommended; existing code still has to be reviewed.
      "no-useless-assignment": "off",
      "preserve-caught-error": "off",
    },
  },
  {
    files: ["test/**/*.test.js"],
    languageOptions: {
      globals: globals.jest,
    },
    rules: {
      "max-len": "off",
    },
  },
];
