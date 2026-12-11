-- 1. Tạo Schema dm (Danh mục) nếu chưa có
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'dm')
BEGIN
    EXEC('CREATE SCHEMA dm');
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dm].[loai_giao_dich]') AND type in (N'U'))
BEGIN
   CREATE TABLE dm.loai_giao_dich (
            [id]         smallint IDENTITY(1,1) PRIMARY KEY,
            [ma]         VARCHAR(20) NOT NULL UNIQUE,     -- Khớp với nhóm_nv VD: BHYT_DV, BHYT_C1 , BHYT_CAP (cấp thẻ bhyt), BHYT_GIAHAN, BHXH_DH 
            [ten]        NVARCHAR(150) NOT NULL,          -- VD:  --là N'Nghiệp vụ BHYT tại đơn vị', 'Nghiệp vụ BHYT tại BHXH QĐ'                                     
            [thu_tu_hien_thi] TINYINT NOT NULL DEFAULT (0),-- Thứ tự hiển thị trên giao diện
            -- Nhóm 'BHXH', 'BHYT' để liên kết với bảng ht.cau_hinh_luong_gd (cấu hình luồng giao dịch, 
            --xem luồng nào tuần tự, luồng nào từ cấp 3 được lên cấp 1)
            [nhom] VARCHAR(20) NOT NULL,
            [trang_thai]    TINYINT NOT NULL DEFAULT 1,         -- 1: Hoạt động, 0: Khóa      
            -- Quản lý dữ liệu hệ thống (Audit Fields)
            [created_at]                DATETIMEOFFSET NOT NULL DEFAULT SYSDATETIMEOFFSET(),
            [created_by]                int NULL,                              -- ID người tạo
            [updated_at]                DATETIMEOFFSET NULL,                      -- Thời điểm sửa
            [updated_by]                int NULL,                              -- ID người sửa
            [deleted_at]                DATETIMEOFFSET NULL,                      -- Thời điểm xóa mềm
            [deleted_by]                int NULL,                              -- ID người xóa mềm
            [is_deleted]                BIT NOT NULL DEFAULT 0,                   -- 0: Dùng, 1: Xóa mềm             
        );
END
GO
--SET IDENTITY_INSERT dm.loai_giao_dich ON;
--SET IDENTITY_INSERT dm.loai_giao_dich OFF;
GO
