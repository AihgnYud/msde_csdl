-- 1. Tạo Schema nv (Nghiệp vụ) nếu chưa có
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'nv')
BEGIN
    EXEC('CREATE SCHEMA nv');
END
GO
-- 2. Tạo Bảng nv.dot_giao_dich
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[nv].[dot_giao_dich]') AND type in (N'U'))
BEGIN
    CREATE TABLE nv.dot_giao_dich (
    [id]                    BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_nv_dot_giao_dich] PRIMARY KEY,
    [nam]                   SMALLINT NOT NULL, -- Đợt giao dịch thuộc năm nào
    [ma_dot]                VARCHAR(60) NOT NULL, -- Mã đợt giao dịch    
    [loai_giao_dich_id]          smallint NOT NULL,       -- join với dm.loai_giao_dich để lấy ma là Mã nhóm nghiệp vụ: BHYT_DV, BHYT_C1 , BHYT_CAP (cấp thẻ bhyt), BHYT_GIAHAN, BHXH_DH 
    dien_ql TINYINT NOT NULL DEFAULT 0, --diện quản lý là cán bộ hay quân lực: 0 là QL, 1 là Cán bộ
    [don_vi_gui_id]         INT NOT NULL,-- Đơn vị gửi hồ sơ
    [don_vi_nhan_id]        INT NULL,
    [so_cong_van]           NVARCHAR(20) NULL,--Số công văn nếu có
    [ngay_cong_van]         DATE NULL,--Ngày công văn nếu có       
    -- Quy ước: 1 = Chờ xử lý/Hiệu lực, 2 = Từ chối, 3 = Chấp nhận/Duyệt, 4 = Trả lại
    [ket_qua_xu_ly]   TINYINT NOT NULL CONSTRAINT [DF_nv_dgd_ket_qua] DEFAULT (1),
    
    [dot_dich_id]           BIGINT NULL,                -- ID đợt đích nếu đợt này được gộp vào đợt khác   
    [loai_lien_ket_dich] TINYINT NULL, -- 1: Chuyển cấp/tạo đợt mới, 2: Gộp đợt
    [so_hs]         INT NOT NULL DEFAULT 0,--Số hồ sơ của đợt giao dịch
    [so_file]               INT NOT NULL DEFAULT 0,           -- Tổng số file đính kèm đang hiệu lực của đợt
    nhom_doi_tuong TINYINT NULL, -- 1 _QN, 2 thân nhân, 3 SV

    -- Các mốc thời gian & người thao tác
    [nguoi_tao_id]          int NOT NULL, -- Người tạo
    [thoi_gian_tao]         DATETIMEOFFSET NOT NULL DEFAULT SYSDATETIMEOFFSET(),

    [nguoi_gui_id]          int NULL, 
    [thoi_gian_gui]         DATETIMEOFFSET NULL,

    [nguoi_nhan_id]         INT NULL,
    [thoi_gian_nhan]        DATETIMEOFFSET NULL,

    [nguoi_xu_ly_id]        INT NULL,
    [thoi_gian_xu_ly]       DATETIMEOFFSET NULL,
    [ghi_chu]               NVARCHAR(250) NULL,
    [trang_thai]    TINYINT NOT NULL DEFAULT 1,         -- 1: Hoạt động, 0: Khóa      
    --------------------------------------------------------------------------------
    [created_at]                DATETIMEOFFSET NOT NULL DEFAULT SYSDATETIMEOFFSET(),
    [created_by]                INT NULL,                              -- ID người tạo
    [updated_at]                DATETIMEOFFSET NULL,                      -- Thời điểm sửa
    [updated_by]                INT NULL,                              -- ID người sửa
    [deleted_at]                DATETIMEOFFSET NULL,                      -- Thời điểm xóa mềm
    [deleted_by]                INT NULL,                              -- ID người xóa mềm
    [is_deleted]                BIT NOT NULL DEFAULT 0,                   -- 0: Dùng, 1: Xóa mềm    
        CONSTRAINT [UQ_nv_dot_giao_dich_nam_ma] UNIQUE ([nam], [ma_dot]),
    CONSTRAINT [FK_nv_dot_giao_dich_dot_dich] FOREIGN KEY ([dot_dich_id]) REFERENCES [nv].[dot_giao_dich] ([id]),
    CONSTRAINT [FK_nv_dot_giao_dich_loai_gd] FOREIGN KEY ([loai_giao_dich_id]) REFERENCES [dm].[loai_giao_dich] ([id]),
    CONSTRAINT [CK_nv_dgd_loai_lien_ket_dich]
        CHECK ([loai_lien_ket_dich] IS NULL OR [loai_lien_ket_dich] IN (1, 2)),
    CONSTRAINT [CK_nv_dgd_dot_dich_loai]
    CHECK (
        ([dot_dich_id] IS NULL AND [loai_lien_ket_dich] IS NULL)
        OR ([dot_dich_id] IS NOT NULL AND [loai_lien_ket_dich] IN (1, 2))
    )
   )
End




