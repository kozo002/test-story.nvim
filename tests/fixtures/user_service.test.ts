import { beforeEach, describe, expect, it, test } from "vitest";

import { UserService } from "../src/user-service";

describe("UserService", () => {
  let service: UserService;

  beforeEach(() => {
    service = new UserService();
  });

  describe("#create", () => {
    it("creates a user", async () => {
      await expect(service.create({ name: "Alice" })).resolves.toMatchObject({
        name: "Alice",
      });
    });

    it.skip("sends a confirmation email", async () => {
      await service.create({ name: "Alice" });
      expect(mailer.deliveries).toHaveLength(1);
    });

    describe("with invalid attributes", () => {
      test(`rejects an empty name`, async () => {
        await expect(service.create({ name: "" })).rejects.toThrow();
      });

      test.todo("rejects a duplicated email");
    });
  });

  describe("#destroy", () => {
    it("removes the user", async () => {
      expect(await service.destroy(1)).toBe(true);
    });
  });
});
