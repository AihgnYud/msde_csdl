-- 1. Tạo Schema hs (Hồ sơ) nếu chưa có
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'hs')
BEGIN
    EXEC('CREATE SCHEMA hs');
END
GO
-- 2. Tạo Bảng hs.ngoai_le
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[hs].[ngoai_le]') AND type in (N'U'))
BEGIN
    CREATE TABLE hs.ngoai_le (
        [id]                        INT IDENTITY(1,1) NOT NULL,
        loai_ngoai_le_id smallint    NOT NULL REFERENCES dm.ngoai_le(id),
        doi_tuong_id bigint not null, 
        giai_quyet_cd_id BIGINT  NULL REFERENCES bhxh.giai_quyet_cd(id),
        ly_do            nvarchar(250) NOT NULL,
        gia_tri_nhap  nvarchar(500) NOT NULL,       -- theo giấy tờ / quyết định
        --Lưu kiểu json
        --{ "so_cccd": "001090012345", "ho_ten": "Nguyễn Văn Á" }
        -- hoặc { "muc_huong_thang": 5230000, "so_thang_dong": 312 }
        gia_tri_he_thong nvarchar(500) NULL,        -- CSDL QG hoặc kết quả tính lại
        --Lưu kiểu json
       -- // gia_tri_he_thong (CSDL QG / ASMS tính lại)
        --{ "so_cccd": "001090012346", "ho_ten": "Nguyễn Văn A" }
        --hoặc { "muc_huong_thang": 5198000, "so_thang_dong": 311 }
        --------------------------------------------------------------------------------
        [created_at]                DATETIMEOFFSET NOT NULL DEFAULT SYSDATETIMEOFFSET(),
        [created_by]                BIGINT NULL,                              -- ID người tạo
        [updated_at]                DATETIMEOFFSET NULL,                      -- Thời điểm sửa
        [updated_by]                BIGINT NULL,                              -- ID người sửa
        [deleted_at]                DATETIMEOFFSET NULL,                      -- Thời điểm xóa mềm
        [deleted_by]                BIGINT NULL,                              -- ID người xóa mềm
        [is_deleted]                BIT NOT NULL DEFAULT 0,                   -- 0: Dùng, 1: Xóa mềm
        --forenky các trường trong danh mục xã, huyện, tỉnh
         FOREIGN KEY (doi_tuong_id) REFERENCES hs.doi_tuong(id) ON DELETE CASCADE 
        )
End