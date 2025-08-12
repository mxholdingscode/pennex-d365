USE [AxDB]
GO

/****** Object:  StoredProcedure [dbo].[Accellos_Shipment_Get_ShipToDetails]    Script Date: 1/23/2015 3:20:29 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


create PROC [dbo].[Accellos_Shipment_Get_ShipToDetails] @SALESORDER VARCHAR(20),@DataAreId VARCHAR(4),@CORECUSTOMER VARCHAR(20) OUTPUT,
      @CUSTACCOUNT VARCHAR(20) OUTPUT,@SHIPTOLOC VARCHAR(20) OUTPUT,@STOREID VARCHAR(20) OUTPUT

AS

DECLARE @SALESREC bigint

BEGIN
      SET NOCOUNT ON


      select @CUSTACCOUNT = CUSTACCOUNT, @SALESREC = RECID from SALESTABLE where SALESID = @SALESORDER and DATAAREAID = @DataAreId

      if @CUSTACCOUNT <> ''
            BEGIN
            select @CORECUSTOMER = CUSTOMERID from TCSHIPLOCATIONXREF where CUSTOMERID = @CUSTACCOUNT and COMPANYID = @DataAreId
            if @@ROWCOUNT = 0
                  select @CORECUSTOMER = CUSTOMERID from TCSHIPLOCATIONXREF where ACTUALCUSTOMERNUMBER = @CUSTACCOUNT and COMPANYID = @DataAreId
                  if @@ROWCOUNT = 0
                        select @CORECUSTOMER = CUSTOMERID from TCCUSTOMERLEVELXREF where CUSTOMERID = @CUSTACCOUNT and COMPANYID = @DataAreId

            
            --relies on VEST record.  If not found, then assumes orders was hand-keyed, or is a drop-ship order and those values are missing/not needed
            select @STOREID = STOREID, @SHIPTOLOC = SHIPTOID from TCEXTENDEDSALESTABLE where DATAAREAID = @DataAreId and REFRECID = @SALESREC
            

            END

END


GO

