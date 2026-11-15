-- CreateTable
CREATE TABLE "ecg_batches" (
    "id" UUID NOT NULL,
    "device_id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "message_id" VARCHAR(64) NOT NULL,
    "sequence" BIGINT,
    "sample_rate" INTEGER NOT NULL,
    "samples" INTEGER[],
    "lead_off" BOOLEAN NOT NULL DEFAULT false,
    "measured_at" TIMESTAMPTZ(3) NOT NULL,
    "received_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ecg_batches_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "ecg_batches_user_id_measured_at_idx" ON "ecg_batches"("user_id", "measured_at" DESC);

-- CreateIndex
CREATE INDEX "ecg_batches_device_id_measured_at_idx" ON "ecg_batches"("device_id", "measured_at" DESC);

-- CreateIndex
CREATE UNIQUE INDEX "ecg_batches_device_id_message_id_key" ON "ecg_batches"("device_id", "message_id");

-- AddForeignKey
ALTER TABLE "ecg_batches" ADD CONSTRAINT "ecg_batches_device_id_fkey" FOREIGN KEY ("device_id") REFERENCES "devices"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ecg_batches" ADD CONSTRAINT "ecg_batches_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
