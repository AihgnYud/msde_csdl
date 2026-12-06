-- 1. Tạo Schema nếu chưa có
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'luutru')
BEGIN
    EXEC('CREATE SCHEMA luutru');
END
GO
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[luutru].[file_dinh_kem]') AND type in (N'U'))
BEGIN
CREATE TABLE [luutru].[file_dinh_kem] (
        [id]                 BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_luutru_file_dinh_kem] PRIMARY KEY,

        -- Thông tin tệp gốc & định dạng
        [ten_file_goc]       NVARCHAR(255) NOT NULL,
        [phan_mo_rong]       VARCHAR(20) NULL,                  -- VD: '.pdf', '.xml', '.xlsx'
        [loai_mime]          VARCHAR(100) NULL,                 -- VD: 'application/pdf'
        [dung_luong_byte]    BIGINT NOT NULL CONSTRAINT [DF_luutru_file_dung_luong] DEFAULT (0),
        [ma_hash_checksum]   VARCHAR(128) NOT NULL,               -- SHA-256 (64 chars) đảm bảo toàn vẹn tệp

        -- Đường dẫn & định danh trên SeaweedFS
        [bucket_ten]         VARCHAR(64) NULL,                  -- Tên bucket/thư mục gốc (nếu dùng S3/Filer)
        [duong_dan_file]     VARCHAR(500) NOT NULL,              -- Đường dẫn theo quy ước trên SeaweedFS
        [seaweed_fid]        VARCHAR(100) NULL,                 -- File ID / fid nếu gọi trực tiếp Volume/Master

        -- Trạng thái nghiệp vụ & lưu trữ
        [trang_thai_ky]      TINYINT NOT NULL CONSTRAINT [DF_luutru_file_tt_ky] DEFAULT (0),       -- 0: Chưa ký, 1: Đã ký số
        [trang_thai_luu_tru] TINYINT NOT NULL CONSTRAINT [DF_luutru_file_tt_luutru] DEFAULT (1),  -- 1: Hợp lệ/Đã lưu, 2: Đang xử lý, 3: Lỗi
        [trang_thai]    TINYINT NOT NULL DEFAULT 1,         -- 1: Hoạt động, 0: Khóa
        -- Quản lý dữ liệu hệ thống (Audit Fields)
        [created_at]                DATETIMEOFFSET NOT NULL DEFAULT SYSDATETIMEOFFSET(),
        [created_by]                int NULL,                              -- ID người tạo
        [updated_at]                DATETIMEOFFSET NULL,                      -- Thời điểm sửa
        [updated_by]                int NULL,                              -- ID người sửa
        [deleted_at]                DATETIMEOFFSET NULL,                      -- Thời điểm xóa mềm
        [deleted_by]                int NULL,                              -- ID người xóa mềm
        [is_deleted]                BIT NOT NULL DEFAULT 0,                   -- 0: Dùng, 1: Xóa mềm  
        CONSTRAINT [CK_luutru_file_dung_luong_nonneg] CHECK ([dung_luong_byte] >= 0)
);

-- Tra cứu nhanh theo đường dẫn file (lọc bản ghi chưa xóa mềm)
    CREATE INDEX [IX_luutru_file_dinh_kem_duong_dan]
        ON [luutru].[file_dinh_kem] ([duong_dan_file])
        INCLUDE ([ten_file_goc], [dung_luong_byte], [ma_hash_checksum], [trang_thai_ky], [trang_thai_luu_tru])
        WHERE [is_deleted] = 0;

    -- Đối soát / kiểm tra trùng tệp theo hash và kích thước
    CREATE INDEX [IX_luutru_file_dinh_kem_hash]
        ON [luutru].[file_dinh_kem] ([ma_hash_checksum], [dung_luong_byte])
        WHERE [is_deleted] = 0;
END
GO