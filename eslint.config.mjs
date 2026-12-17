import eslint from "@eslint/js";
import next from "eslint-config-next";

const config = [
  eslint.configs.recommended,
  ...next,
  {
    ignores: [".next/**", "node_modules/**", "coverage/**", "prisma/migrations/**"]
  },
  {
    files: ["**/*.ts", "**/*.tsx"],
    rules: {
      "no-undef": "off",
      "no-unused-vars": "off"
    }
  }
];

export default config;
