/*
 * Aurora R7 WMAX/AMW1 ASL reference excerpt
 * Extracted from project_base/dsdt.dsl for documentation purposes only.
 * Contains ONLY: AMW1 device scaffold, RWIO, WMAX, LEDI, SETB.
 * Omitted: unrelated methods/fields, OEM identifiers, MSDM/SLIC, and full DSDT context.
 * Supporting AMW1 helpers referenced by LEDI/SETB (IICD, ICPC, RCPC, SRST, SETC) omitted.
 */


        /* --- excerpt lines 40863-40876 --- */
        Device (AMW1)
        {
            Mutex (WMIX, 0x01)
            Name (_HID, "PNP0C14" /* Windows Management Instrumentation Device */)  // _HID: Hardware ID
            Name (_UID, "AWCC")  // _UID: Unique ID
            Name (_WDG, Buffer (0x28)
            {
                /* 0000 */  0xCE, 0x91, 0x05, 0xA7, 0x97, 0xA9, 0xDA, 0x11,  // ........
                /* 0008 */  0xB0, 0x12, 0xB6, 0x22, 0xA1, 0xEF, 0x54, 0x92,  // ..."..T.
                /* 0010 */  0x41, 0x58, 0x01, 0x02, 0x21, 0x12, 0x90, 0x05,  // AX..!...
                /* 0018 */  0x66, 0xD5, 0xD1, 0x11, 0xB2, 0xF0, 0x00, 0xA0,  // f.......
                /* 0020 */  0xC9, 0x06, 0x29, 0x10, 0x4D, 0x46, 0x01, 0x00   // ..).MF..
            })
            Method (IICD, 0, NotSerialized)

        /* --- excerpt lines 40927-40940 --- */
            OperationRegion (IOAC, SystemIO, IOBA, 0x10)
            Field (IOAC, ByteAcc, NoLock, Preserve)
            {
                IOA0,   8, 
                IOA1,   8, 
                IOA2,   8, 
                IOA3,   8, 
                IOA4,   8, 
                IOA5,   8, 
                IOA6,   16, 
                IOA7,   8, 
                IOA8,   8
            }


        /* --- excerpt lines 40941-40984 --- */
            Method (RWIO, 3, NotSerialized)
            {
                Local0 = IOA1 /* \_SB_.AMW1.IOA1 */
                IOA1 = Local0
                IOA2 = Zero
                IOA3 = 0x80
                IOA4 = Arg2
                IOA5 = One
                IOA2 = 0x04
                If ((Arg2 == 0x03))
                {
                    IOA4 = Arg1
                }

                IOA6 = Arg0
                IOA7 = Zero
                IOA0 = One
                Local1 = Zero
                While ((Local1 < 0xFF))
                {
                    Local1 += One
                    Local0 = IOA1 /* \_SB_.AMW1.IOA1 */
                    Local0 &= One
                    If ((Local0 == One))
                    {
                        Break
                    }
                }

                IOA8 = 0x31
                IOA0 = 0xC0
                If ((Arg2 == 0x02))
                {
                    Local0 = IOA4 /* \_SB_.AMW1.IOA4 */
                    Return (Local0)
                }
                ElseIf ((Arg2 == 0x03))
                {
                    Return (0xEE)
                }

                Return (0xCC)
            }


        /* --- excerpt lines 40985-42455 --- */
            Method (WMAX, 3, Serialized)
            {
                IICB = Zero
                IICB = (I2CB & 0xFFFFFFFFFFFFFFF0)
                OperationRegion (ICB0, SystemMemory, IICB, 0x0300)
                Field (ICB0, DWordAcc, NoLock, Preserve)
                {
                    IC00,   8, 
                    Offset (0x04), 
                    IC04,   32, 
                    Offset (0x10), 
                    IC10,   32, 
                    Offset (0x1C), 
                    IC1C,   32, 
                    IC20,   32, 
                    Offset (0x6C), 
                    IC6C,   8, 
                    Offset (0x70), 
                    IC70,   32, 
                    Offset (0x7C), 
                    IC7C,   32, 
                    IC80,   32, 
                    Offset (0x9C), 
                    IC9C,   8, 
                    Offset (0x204), 
                    IC24,   8
                }

                If ((Arg1 == 0x03))
                {
                    DBG8 = 0x50
                    Name (OAA1, Buffer (0x64){})
                    OAA1 = Arg2
                    CreateDWordField (OAA1, Zero, OAE0)
                    CreateDWordField (OAA1, One, OAE1)
                    CreateDWordField (OAA1, 0x02, OAE2)
                    CreateDWordField (OAA1, 0x03, OAE3)
                    CreateDWordField (OAA1, 0x04, OAE4)
                    CreateDWordField (OAA1, 0x05, OAE5)
                    CreateDWordField (OAA1, 0x06, OAE6)
                    CreateDWordField (OAA1, 0x07, OAE7)
                    IBRI = OAE4 /* \_SB_.AMW1.WMAX.OAE4 */
                    SETB (IBRI, One)
                }

                If ((Arg1 == 0x12))
                {
                    Name (OAA0, Buffer (0x64){})
                    OAA0 = Arg2
                    CreateDWordField (OAA0, Zero, OAF0)
                    CreateDWordField (OAA0, One, OAF1)
                    CreateDWordField (OAA0, 0x02, OAF2)
                    CreateDWordField (OAA0, 0x03, OAF3)
                    CreateDWordField (OAA0, 0x04, OAF4)
                    CreateDWordField (OAA0, 0x05, OAF5)
                    CreateDWordField (OAA0, 0x06, OAF6)
                    CreateDWordField (OAA0, 0x07, OAF7)
                    DBG8 = 0x51
                    II1R = OAF6 /* \_SB_.AMW1.WMAX.OAF6 */
                    II1G = OAF5 /* \_SB_.AMW1.WMAX.OAF5 */
                    II1B = OAF4 /* \_SB_.AMW1.WMAX.OAF4 */
                    II2R = II1R /* \_SB_.II1R */
                    II2G = II1G /* \_SB_.II1G */
                    II2B = II1B /* \_SB_.II1B */
                    II3R = II1R /* \_SB_.II1R */
                    II3G = II1G /* \_SB_.II1G */
                    II3B = II1B /* \_SB_.II1B */
                    IETR = II1R /* \_SB_.II1R */
                    IETG = II1G /* \_SB_.II1G */
                    IETB = II1B /* \_SB_.II1B */
                    If ((OAF7 == 0xFF))
                    {
                        SAVF = Zero
                    }

                    If ((OAF7 == Zero))
                    {
                        SAVF = One
                    }

                    Local0 = (OAF0 & One)
                    If ((Local0 == One))
                    {
                        IIHS = One
                    }
                    Else
                    {
                        IIHS = Zero
                    }

                    Local0 = (OAF0 & 0x02)
                    If ((Local0 == 0x02))
                    {
                        IILS = One
                    }
                    Else
                    {
                        IILS = Zero
                    }

                    Local0 = (OAF0 & 0x04)
                    If ((Local0 == 0x04))
                    {
                        IIRS = One
                    }
                    Else
                    {
                        IIRS = Zero
                    }

                    If ((SAVF == One))
                    {
                        If ((IIHS == One))
                        {
                            Local1 = (OAF6 & 0xFF)
                            CM72 = 0x85
                            CM73 = Local1
                            Local1 = (OAF5 & 0xFF)
                            CM72 = 0x86
                            CM73 = Local1
                            Local1 = (OAF4 & 0xFF)
                            CM72 = 0x87
                            CM73 = Local1
                        }

                        If ((IILS == One))
                        {
                            Local1 = (OAF6 & 0xFF)
                            CM72 = 0x88
                            CM73 = Local1
                            Local1 = (OAF5 & 0xFF)
                            CM72 = 0x89
                            CM73 = Local1
                            Local1 = (OAF4 & 0xFF)
                            CM72 = 0x8A
                            CM73 = Local1
                        }

                        If ((IIRS == One))
                        {
                            Local1 = (OAF6 & 0xFF)
                            CM72 = 0x8B
                            CM73 = Local1
                            Local1 = (OAF5 & 0xFF)
                            CM72 = 0x8C
                            CM73 = Local1
                            Local1 = (OAF4 & 0xFF)
                            CM72 = 0x8D
                            CM73 = Local1
                        }
                    }

                    ICPC ()
                    If ((IIHS == One))
                    {
                        IC6C = Zero
                        IC04 = 0x60
                        IC00 = 0x45
                        IC1C = 0x74
                        IC20 = 0xA0
                        IC7C = 0x001C001C
                        IC6C = One
                        While (One)
                        {
                            If ((IC9C == One))
                            {
                                Break
                            }
                        }

                        IETB &= 0xFF
                        IC10 = 0x040B
                        IICD ()
                        Local0 = IETB /* \_SB_.IETB */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        IETG &= 0xFF
                        IC10 = 0x040C
                        IICD ()
                        Local0 = IETG /* \_SB_.IETG */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        IETR &= 0xFF
                        IC10 = 0x040D
                        IICD ()
                        Local0 = IETR /* \_SB_.IETR */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                    }

                    If ((IILS == One))
                    {
                        IC6C = Zero
                        IC04 = 0x60
                        IC00 = 0x45
                        IC1C = 0x74
                        IC20 = 0xA0
                        IC7C = 0x001C001C
                        IC6C = One
                        While (One)
                        {
                            If ((IC9C == One))
                            {
                                Break
                            }
                        }

                        II1R &= 0xFF
                        IC10 = 0x0402
                        IICD ()
                        Local0 = II1R /* \_SB_.II1R */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        II1G &= 0xFF
                        IC10 = 0x0403
                        IICD ()
                        Local0 = II1G /* \_SB_.II1G */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        II1B &= 0xFF
                        IC10 = 0x0404
                        IICD ()
                        Local0 = II1B /* \_SB_.II1B */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        II2R &= 0xFF
                        IC10 = 0x0405
                        IICD ()
                        Local0 = II2R /* \_SB_.II2R */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        II2G &= 0xFF
                        IC10 = 0x0406
                        IICD ()
                        Local0 = II2G /* \_SB_.II2G */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        II2B &= 0xFF
                        IC10 = 0x0407
                        IICD ()
                        Local0 = II2B /* \_SB_.II2B */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        II3R &= 0xFF
                        IC10 = 0x0408
                        IICD ()
                        Local0 = II3R /* \_SB_.II3R */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        II3G &= 0xFF
                        IC10 = 0x0409
                        IICD ()
                        Local0 = II3G /* \_SB_.II3G */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        II3B &= 0xFF
                        IC10 = 0x040A
                        IICD ()
                        Local0 = II3B /* \_SB_.II3B */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                    }

                    If ((IIRS == One))
                    {
                        IC6C = Zero
                        IC04 = 0x61
                        IC00 = 0x45
                        IC1C = 0x74
                        IC20 = 0xA0
                        IC7C = 0x001C001C
                        IC6C = One
                        While (One)
                        {
                            If ((IC9C == One))
                            {
                                Break
                            }
                        }

                        II1R &= 0xFF
                        IC10 = 0x0402
                        IICD ()
                        Local0 = II1R /* \_SB_.II1R */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        II1G &= 0xFF
                        IC10 = 0x0403
                        IICD ()
                        Local0 = II1G /* \_SB_.II1G */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        II1B &= 0xFF
                        IC10 = 0x0404
                        IICD ()
                        Local0 = II1B /* \_SB_.II1B */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        II2R &= 0xFF
                        IC10 = 0x0405
                        IICD ()
                        Local0 = II2R /* \_SB_.II2R */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        II2G &= 0xFF
                        IC10 = 0x0406
                        IICD ()
                        Local0 = II2G /* \_SB_.II2G */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        II2B &= 0xFF
                        IC10 = 0x0407
                        IICD ()
                        Local0 = II2B /* \_SB_.II2B */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        II3R &= 0xFF
                        IC10 = 0x0408
                        IICD ()
                        Local0 = II3R /* \_SB_.II3R */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        II3G &= 0xFF
                        IC10 = 0x0409
                        IICD ()
                        Local0 = II3G /* \_SB_.II3G */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                        II3B &= 0xFF
                        IC10 = 0x040A
                        IICD ()
                        Local0 = II3B /* \_SB_.II3B */
                        Local0 += 0x0200
                        IC10 = Local0
                        IICD ()
                    }

                    RCPC ()
                }

                If ((Arg1 == 0x10))
                {
                    DBG8 = 0xA0
                    Name (ACA0, Buffer (0x64){})
                    ACA0 = Arg2
                    CreateByteField (ACA0, Zero, ACF0)
                    CreateByteField (ACA0, One, ACF1)
                    CreateByteField (ACA0, 0x02, ACF2)
                    CreateByteField (ACA0, 0x03, ACF3)
                    CreateByteField (ACA0, 0x04, ACF4)
                    CreateByteField (ACA0, 0x05, ACF5)
                    CreateByteField (ACA0, 0x06, ACF6)
                    CreateByteField (ACA0, 0x07, ACF7)
                    CreateByteField (ACA0, 0x08, ACF8)
                    CreateByteField (ACA0, 0x09, ACF9)
                    Switch (ACF0)
                    {
                        Case (One)
                        {
                            DBG8 = 0xA1
                            If ((CPUK == One))
                            {
                                Return (0x02)
                            }
                            Else
                            {
                                Return (One)
                            }

                            Break
                        }
                        Case (0x02)
                        {
                            DBG8 = 0xA2
                            If ((CPUK == One))
                            {
                                Return (0x00010303)
                            }
                            Else
                            {
                                Return (0x0303)
                            }

                            Break
                        }
                        Case (0x03)
                        {
                            DBG8 = 0xA3
                            If ((CPUK == One))
                            {
                                DBG8 = 0xB8
                                If ((ACF1 == Zero))
                                {
                                    Return (0x0132)
                                }
                                ElseIf ((ACF1 == One))
                                {
                                    Return (0x36)
                                }
                                ElseIf ((ACF1 == 0x02))
                                {
                                    Return (0x3A)
                                }
                                ElseIf ((ACF1 == 0x03))
                                {
                                    Return (0x0101)
                                }
                                ElseIf ((ACF1 == 0x04))
                                {
                                    Return (0x0103)
                                }
                                ElseIf ((ACF1 == 0x05))
                                {
                                    Return (0x0106)
                                }
                                ElseIf ((ACF1 == 0x06))
                                {
                                    Return (0x0164)
                                }
                            }
                            Else
                            {
                                DBG8 = 0xB9
                                If ((ACF1 == Zero))
                                {
                                    Return (0x32)
                                }
                                ElseIf ((ACF1 == One))
                                {
                                    Return (0x36)
                                }
                                ElseIf ((ACF1 == 0x02))
                                {
                                    Return (0x3A)
                                }
                                ElseIf ((ACF1 == 0x03))
                                {
                                    Return (0x0101)
                                }
                                ElseIf ((ACF1 == 0x04))
                                {
                                    Return (0x0103)
                                }
                                ElseIf ((ACF1 == 0x05))
                                {
                                    Return (0x0106)
                                }
                            }

                            Break
                        }
                        Case (0x04)
                        {
                            DBG8 = 0xA4
                            If ((ACF1 == One))
                            {
                                Local0 = RWIO (0x28, Zero, 0x02)
                                If ((Local0 == Zero))
                                {
                                    Return (Zero)
                                }
                                Else
                                {
                                    Local0 -= 0x40
                                    Return (Local0)
                                }
                            }
                            ElseIf ((ACF1 == 0x03))
                            {
                                Local0 = RWIO (0x2B, Zero, 0x02)
                                If ((Local0 == Zero))
                                {
                                    Return (Zero)
                                }
                                Else
                                {
                                    Local0 -= 0x40
                                    Return (Local0)
                                }
                            }
                            ElseIf ((ACF1 == 0x06))
                            {
                                Local0 = RWIO (0x0180, Zero, 0x02)
                                If ((Local0 == Zero))
                                {
                                    Return (Zero)
                                }
                                Else
                                {
                                    Local0 -= 0x40
                                    Return (Local0)
                                }
                            }
                            Else
                            {
                                Return (0xFFFFFFFF)
                            }

                            Break
                        }
                        Case (0x05)
                        {
                            DBG8 = 0xA5
                            If ((CPUK == One))
                            {
                                DBG8 = 0xB0
                                If ((ACF1 == 0x32))
                                {
                                    Local3 = RWIO (0x2C, Zero, 0x02)
                                    Local4 = RWIO (0x2D, Zero, 0x02)
                                    Local5 = Local4
                                    Local5 <<= 0x08
                                    Local5 |= Local3
                                    If (((Local5 == Zero) | (Local5 == 0xFFFF)))
                                    {
                                        Return (Zero)
                                    }
                                    Else
                                    {
                                        Local5 &= 0xFFFF
                                        Divide (0x005265C0, Local5, Local6, Local5)
                                        Return (Local5)
                                    }
                                }
                                ElseIf ((ACF1 == 0x3A))
                                {
                                    Local3 = RWIO (0x2E, Zero, 0x02)
                                    Local4 = RWIO (0x2F, Zero, 0x02)
                                    Local5 = Local4
                                    Local5 <<= 0x08
                                    Local5 |= Local3
                                    If (((Local5 == Zero) | (Local5 == 0xFFFF)))
                                    {
                                        Return (Zero)
                                    }
                                    Else
                                    {
                                        Local5 &= 0xFFFF
                                        Divide (0x005265C0, Local5, Local6, Local5)
                                        Return (Local5)
                                    }
                                }
                                ElseIf ((ACF1 == 0x36))
                                {
                                    Local3 = RWIO (0x30, Zero, 0x02)
                                    Local4 = RWIO (0x31, Zero, 0x02)
                                    Local5 = Local4
                                    Local5 <<= 0x08
                                    Local5 |= Local3
                                    If (((Local5 == Zero) | (Local5 == 0xFFFF)))
                                    {
                                        Return (Zero)
                                    }
                                    Else
                                    {
                                        Local5 &= 0xFFFF
                                        Divide (0x005265C0, Local5, Local6, Local5)
                                        Return (Local5)
                                    }
                                }
                                Else
                                {
                                    Return (0xFFFFFFFF)
                                }
                            }
                            Else
                            {
                                DBG8 = 0xB1
                                If ((ACF1 == 0x32))
                                {
                                    Local3 = RWIO (0x2C, Zero, 0x02)
                                    Local4 = RWIO (0x2D, Zero, 0x02)
                                    Local5 = Local4
                                    Local5 <<= 0x08
                                    Local5 |= Local3
                                    If (((Local5 == Zero) | (Local5 == 0xFFFF)))
                                    {
                                        Return (Zero)
                                    }
                                    Else
                                    {
                                        Local5 &= 0xFFFF
                                        Divide (0x005265C0, Local5, Local6, Local5)
                                        Return (Local5)
                                    }
                                }
                                ElseIf ((ACF1 == 0x3A))
                                {
                                    Local3 = RWIO (0x2E, Zero, 0x02)
                                    Local4 = RWIO (0x2F, Zero, 0x02)
                                    Local5 = Local4
                                    Local5 <<= 0x08
                                    Local5 |= Local3
                                    If (((Local5 == Zero) | (Local5 == 0xFFFF)))
                                    {
                                        Return (Zero)
                                    }
                                    Else
                                    {
                                        Local5 &= 0xFFFF
                                        Divide (0x005265C0, Local5, Local6, Local5)
                                        Return (Local5)
                                    }
                                }
                                ElseIf ((ACF1 == 0x36))
                                {
                                    Local3 = RWIO (0x30, Zero, 0x02)
                                    Local4 = RWIO (0x31, Zero, 0x02)
                                    Local5 = Local4
                                    Local5 <<= 0x08
                                    Local5 |= Local3
                                    If (((Local5 == Zero) | (Local5 == 0xFFFF)))
                                    {
                                        Return (Zero)
                                    }
                                    Else
                                    {
                                        Local5 &= 0xFFFF
                                        Divide (0x005265C0, Local5, Local6, Local5)
                                        Return (Local5)
                                    }
                                }
                                Else
                                {
                                    Return (0xFFFFFFFF)
                                }
                            }

                            Break
                        }
                        Case (0x06)
                        {
                            DBG8 = 0xA6
                            If ((CPUK == One))
                            {
                                DBG8 = 0xB2
                                If ((ACF1 == 0x32))
                                {
                                    Local0 = RWIO (0x36, Zero, 0x02)
                                    If ((Local0 == Zero))
                                    {
                                        Return (Zero)
                                    }
                                    ElseIf ((Local0 == 0xFF))
                                    {
                                        Return (0x64)
                                    }
                                    Else
                                    {
                                        Local0 &= 0xFF
                                        Local0 *= 0x64
                                        Divide (Local0, 0xFF, Local1, Local0)
                                        Return (Local0)
                                    }
                                }
                                ElseIf ((ACF1 == 0x3A))
                                {
                                    Local0 = RWIO (0x37, Zero, 0x02)
                                    If ((Local0 == Zero))
                                    {
                                        Return (Zero)
                                    }
                                    ElseIf ((Local0 == 0xFF))
                                    {
                                        Return (0x64)
                                    }
                                    Else
                                    {
                                        Local0 &= 0xFF
                                        Local0 *= 0x64
                                        Divide (Local0, 0xFF, Local1, Local0)
                                        Return (Local0)
                                    }
                                }
                                ElseIf ((ACF1 == 0x36))
                                {
                                    Local0 = RWIO (0x38, Zero, 0x02)
                                    If ((Local0 == Zero))
                                    {
                                        Return (Zero)
                                    }
                                    ElseIf ((Local0 == 0xFF))
                                    {
                                        Return (0x64)
                                    }
                                    Else
                                    {
                                        Local0 &= 0xFF
                                        Local0 *= 0x64
                                        Divide (Local0, 0xFF, Local1, Local0)
                                        Return (Local0)
                                    }
                                }
                                Else
                                {
                                    Return (0xFFFFFFFF)
                                }
                            }
                            Else
                            {
                                DBG8 = 0xB3
                                If ((ACF1 == 0x32))
                                {
                                    Local0 = RWIO (0x36, Zero, 0x02)
                                    If ((Local0 == Zero))
                                    {
                                        Return (Zero)
                                    }
                                    ElseIf ((Local0 == 0xFF))
                                    {
                                        Return (0x64)
                                    }
                                    Else
                                    {
                                        Local0 &= 0xFF
                                        Local0 *= 0x64
                                        Divide (Local0, 0xFF, Local1, Local0)
                                        Return (Local0)
                                    }
                                }
                                ElseIf ((ACF1 == 0x3A))
                                {
                                    Local0 = RWIO (0x37, Zero, 0x02)
                                    If ((Local0 == Zero))
                                    {
                                        Return (Zero)
                                    }
                                    ElseIf ((Local0 == 0xFF))
                                    {
                                        Return (0x64)
                                    }
                                    Else
                                    {
                                        Local0 &= 0xFF
                                        Local0 *= 0x64
                                        Divide (Local0, 0xFF, Local1, Local0)
                                        Return (Local0)
                                    }
                                }
                                ElseIf ((ACF1 == 0x36))
                                {
                                    Local0 = RWIO (0x38, Zero, 0x02)
                                    If ((Local0 == Zero))
                                    {
                                        Return (Zero)
                                    }
                                    ElseIf ((Local0 == 0xFF))
                                    {
                                        Return (0x64)
                                    }
                                    Else
                                    {
                                        Local0 &= 0xFF
                                        Local0 *= 0x64
                                        Divide (Local0, 0xFF, Local1, Local0)
                                        Return (Local0)
                                    }
                                }
                                Else
                                {
                                    Return (0xFFFFFFFF)
                                }
                            }

                            Break
                        }
                        Case (0x07)
                        {
                            DBG8 = 0xA7
                            If ((ACF1 == 0x64))
                            {
                                If ((CPUK == One))
                                {
                                    Return (One)
                                }
                                Else
                                {
                                    Return (0xFFFFFFFF)
                                }
                            }

                            Break
                        }
                        Case (0x08)
                        {
                            DBG8 = 0xA8
                            If ((CPUK == One))
                            {
                                DBG8 = 0xB4
                                If ((AC02 == 0x32))
                                {
                                    Return (0x14B4)
                                }
                                ElseIf ((AC02 == 0x3A))
                                {
                                    Return (0x01F4)
                                }
                                ElseIf ((AC02 == 0x36))
                                {
                                    Return (0x0636)
                                }
                                Else
                                {
                                    Return (0xFFFFFFFF)
                                }
                            }
                            Else
                            {
                                DBG8 = 0xB5
                                If ((AC02 == 0x32))
                                {
                                    Return (0x0640)
                                }
                                ElseIf ((AC02 == 0x36))
                                {
                                    Return (0x01F4)
                                }
                                ElseIf ((AC02 == 0x3A))
                                {
                                    Return (0x01F4)
                                }
                                Else
                                {
                                    Return (0xFFFFFFFF)
                                }
                            }

                            Break
                        }
                        Case (0x09)
                        {
                            DBG8 = 0xA9
                            If ((CPUK == One))
                            {
                                DBG8 = 0xB6
                                If ((AC02 == 0x32))
                                {
                                    Return (0x14B4)
                                }
                                ElseIf ((AC02 == 0x3A))
                                {
                                    Return (0x1130)
                                }
                                ElseIf ((AC02 == 0x36))
                                {
                                    Return (0x1194)
                                }
                                Else
                                {
                                    Return (0xFFFFFFFF)
                                }
                            }
                            Else
                            {
                                DBG8 = 0xB7
                                If ((AC02 == 0x32))
                                {
                                    Return (0x1388)
                                }
                                ElseIf ((AC02 == 0x36))
                                {
                                    Return (0x1130)
                                }
                                ElseIf ((AC02 == 0x3A))
                                {
                                    Return (0x1130)
                                }
                                Else
                                {
                                    Return (0xFFFFFFFF)
                                }
                            }

                            Break
                        }
                        Default
                        {
                            Return (0xFFFFFFFF)
                            Break
                        }

                    }
                }

                If ((Arg1 == 0x11))
                {
                    Name (ACB0, Buffer (0x32){})
                    ACB0 = Arg2
                    CreateByteField (ACB0, Zero, AC01)
                    CreateByteField (ACB0, One, AC02)
                    CreateByteField (ACB0, 0x02, AC03)
                    CreateByteField (ACB0, 0x03, AC04)
                    Switch (AC01)
                    {
                        Case (One)
                        {
                            DBG8 = 0xAA
                            If ((AC02 == One))
                            {
                                Local0 = RWIO (0x80, Zero, 0x02)
                                Local0 &= 0x1F
                                Local1 = RWIO (0x80, Local0, 0x03)
                                If ((Local1 == 0xEE))
                                {
                                    Local0 = RWIO (0x81, Zero, 0x02)
                                    Local0 &= 0x1F
                                    Local1 = RWIO (0x81, Local0, 0x03)
                                    If ((Local1 == 0xEE))
                                    {
                                        Local0 = RWIO (0x82, Zero, 0x02)
                                        Local0 &= 0x1F
                                        Local1 = RWIO (0x82, Local0, 0x03)
                                        If ((Local1 == 0xEE))
                                        {
                                            Return (Zero)
                                        }
                                        Else
                                        {
                                            Return (One)
                                        }
                                    }
                                    Else
                                    {
                                        Return (One)
                                    }
                                }
                                Else
                                {
                                    Return (One)
                                }
                            }
                            ElseIf ((AC02 == 0x02))
                            {
                                Local0 = RWIO (0x80, Zero, 0x02)
                                Local0 |= 0xE0
                                Local1 = RWIO (0x80, Local0, 0x03)
                                If ((Local1 == 0xEE))
                                {
                                    Local0 = RWIO (0x81, Zero, 0x02)
                                    Local0 |= 0xE0
                                    Local1 = RWIO (0x81, Local0, 0x03)
                                    If ((Local1 == 0xEE))
                                    {
                                        Local0 = RWIO (0x82, Zero, 0x02)
                                        Local0 |= 0xE0
                                        Local1 = RWIO (0x82, Local0, 0x03)
                                        If ((Local1 == 0xEE))
                                        {
                                            Return (Zero)
                                        }
                                        Else
                                        {
                                            Return (One)
                                        }
                                    }
                                    Else
                                    {
                                        Return (One)
                                    }
                                }
                                Else
                                {
                                    Return (One)
                                }
                            }

                            Return (One)
                            Break
                        }
                        Case (0x02)
                        {
                            DBG8 = 0xAB
                            If ((AC02 == 0x32))
                            {
                                Local0 = (AC03 * 0xFF)
                                Divide (Local0, 0x64, Local1, Local0)
                                Local0 = RWIO (0x36, Local0, 0x03)
                                If ((Local0 == 0xEE))
                                {
                                    Return (Zero)
                                }
                                Else
                                {
                                    Return (One)
                                }
                            }
                            ElseIf ((AC02 == 0x3A))
                            {
                                Local0 = (AC03 * 0xFF)
                                Divide (Local0, 0x64, Local1, Local0)
                                Local0 = RWIO (0x37, Local0, 0x03)
                                If ((Local0 == 0xEE))
                                {
                                    Return (Zero)
                                }
                                Else
                                {
                                    Return (One)
                                }
                            }
                            ElseIf ((AC02 == 0x36))
                            {
                                Local0 = (AC03 * 0xFF)
                                Divide (Local0, 0x64, Local1, Local0)
                                Local0 = RWIO (0x38, Local0, 0x03)
                                If ((Local0 == 0xEE))
                                {
                                    Return (Zero)
                                }
                                Else
                                {
                                    Return (One)
                                }
                            }
                            Else
                            {
                                Return (One)
                            }

                            Break
                        }
                        Default
                        {
                            Break
                        }

                    }
                }

                If ((Arg1 == 0x1A))
                {
                    DBG8 = 0xE0
                    Name (OAG0, Buffer (0x64){})
                    OAG0 = Arg2
                    CreateByteField (OAG0, Zero, OAH0)
                    CreateByteField (OAG0, One, OAH1)
                    CreateByteField (OAG0, 0x02, OAH2)
                    CreateByteField (OAG0, 0x03, OAH3)
                    Switch (OAH0)
                    {
                        Case (One)
                        {
                            DBG8 = 0xE1
                            If ((OAH1 == One))
                            {
                                DBG8 = 0xE2
                                Return (One)
                            }
                            ElseIf ((OAH1 == 0x02))
                            {
                                DBG8 = 0xE3
                                CM72 = 0xAF
                                Local0 = CM73 /* \_SB_.CM73 */
                                DBG8 = Local0
                                Return (Local0)
                            }
                            ElseIf ((OAH1 == 0x03))
                            {
                                DBG8 = 0xE4
                                Return (0x02)
                            }
                        }
                        Case (0x02)
                        {
                            DBG8 = 0xE7
                            If ((OAH1 == One))
                            {
                                DBG8 = 0xE2
                                Return (One)
                            }
                            ElseIf ((OAH1 == 0x02))
                            {
                                DBG8 = 0xE3
                                CM72 = 0xAA
                                Local1 = CM73 /* \_SB_.CM73 */
                                CM72 = 0xAB
                                Local2 = CM73 /* \_SB_.CM73 */
                                Local3 = Local2
                                Local3 <<= 0x08
                                Local3 |= Local1
                                If (((Local3 == Zero) | (Local3 == 0xFFFF)))
                                {
                                    Return (Zero)
                                }
                                Else
                                {
                                    Return (Local3)
                                }
                            }
                            ElseIf ((OAH1 == 0x03))
                            {
                                DBG8 = 0xE4
                                Return (0x02)
                            }
                        }
                        Case (0x03)
                        {
                            If ((OAH1 == One))
                            {
                                DBG8 = 0xE5
                                Return (One)
                            }
                            ElseIf ((OAH1 == 0x02))
                            {
                                DBG8 = 0xE6
                                CM72 = 0xAC
                                Local4 = CM73 /* \_SB_.CM73 */
                                CM72 = 0xAD
                                Local5 = CM73 /* \_SB_.CM73 */
                                Local6 = Local5
                                Local6 <<= 0x08
                                Local6 |= Local4
                                If (((Local6 == Zero) | (Local6 == 0xFFFF)))
                                {
                                    Return (Zero)
                                }
                                Else
                                {
                                    Return (Local6)
                                }
                            }
                            ElseIf ((OAH1 == 0x03))
                            {
                                DBG8 = 0xE7
                                Return (0x02)
                            }
                        }

                    }
                }

                If ((Arg1 == 0x0D))
                {
                    CM72 = 0x61
                    Local0 = CM73 /* \_SB_.CM73 */
                    CM72 = 0x66
                    Local1 = CM73 /* \_SB_.CM73 */
                    CM72 = 0x65
                    Local2 = CM73 /* \_SB_.CM73 */
                    Local3 = Zero
                    If ((CPUK == One))
                    {
                        If ((Local0 == Zero))
                        {
                            Local0 = 0x02
                        }
                        Else
                        {
                            Local0 = One
                        }
                    }
                    Else
                    {
                        If ((Local0 == Zero))
                        {
                            Local0 = 0x02
                        }
                        Else
                        {
                            Local0 = One
                        }

                        Local1 = Zero
                    }

                    Local3 = (Local1 << 0x08)
                    Local3 |= Local0
                    Local0 = (Local2 << 0x10)
                    Local3 |= Local0
                    Return (Local3)
                }

                If ((Arg1 == 0x0E))
                {
                    Name (OCUI, Buffer (0x32){})
                    OCUI = Arg2
                    CreateByteField (OCUI, Zero, OCA0)
                    CreateByteField (OCUI, One, OCA1)
                    CreateByteField (OCUI, 0x02, OCA2)
                    CreateByteField (OCUI, 0x03, OCA3)
                    If ((CPUK == One))
                    {
                        Switch (OCA0)
                        {
                            Case (Zero)
                            {
                                CM72 = 0x66
                                CM73 = 0x02
                                CM72 = 0x66
                                Local0 = CM73 /* \_SB_.CM73 */
                                If ((Local0 == 0x02))
                                {
                                    WCA1 = Arg1
                                    IOB2 = 0xAD
                                    Return (Zero)
                                }
                                Else
                                {
                                    Return (One)
                                }

                                Break
                            }
                            Case (One)
                            {
                                CM72 = 0x66
                                CM73 = One
                                CM72 = 0x66
                                Local0 = CM73 /* \_SB_.CM73 */
                                If ((Local0 == One))
                                {
                                    WCA1 = Arg1
                                    IOB2 = 0xAD
                                    Return (Zero)
                                }
                                Else
                                {
                                    Return (One)
                                }

                                Break
                            }

                        }
                    }
                    Else
                    {
                        Return (One)
                    }
                }

                If ((Arg1 == 0x0F))
                {
                    If ((CPUK == One))
                    {
                        CM72 = 0x65
                        CM73 = Zero
                        CM72 = 0x65
                        Local0 = CM73 /* \_SB_.CM73 */
                        If ((Local0 == Zero))
                        {
                            Return (Zero)
                        }
                        Else
                        {
                            Return (One)
                        }
                    }
                    Else
                    {
                        Return (One)
                    }
                }

                If ((Arg1 == 0x17))
                {
                    Name (MOCC, Buffer (0x32){})
                    MOCC = Arg2
                    CreateByteField (MOCC, Zero, MOC0)
                    CreateByteField (MOCC, One, MOC1)
                    CreateByteField (MOCC, 0x02, MOC2)
                    CreateByteField (MOCC, 0x03, MOC3)
                    Switch (MOC0)
                    {
                        Case (One)
                        {
                            Return (PRFC) /* \PRFC */
                        }
                        Case (0x02)
                        {
                            Return (APRF) /* \APRF */
                        }
                        Case (0x03)
                        {
                            If ((MOC1 > PRFC))
                            {
                                Return (0xFFFFFFFF)
                            }
                            ElseIf ((MOC1 == APRF))
                            {
                                Return (One)
                            }
                            Else
                            {
                                WCA1 = Arg1
                                WCA2 = MOC1 /* \_SB_.AMW1.WMAX.MOC1 */
                                IOB2 = 0xAD
                                Return (Zero)
                            }
                        }
                        Case (0x04)
                        {
                            If ((MOC1 > PRFC))
                            {
                                Return (0xFFFFFFFF)
                            }

                            Switch (MOC1)
                            {
                                Case (Zero)
                                {
                                    Switch (MOC2)
                                    {
                                        Case (One)
                                        {
                                            If ((MRCK == One))
                                            {
                                                Return (0x0532)
                                            }
                                            Else
                                            {
                                                Return (0x03E8)
                                            }
                                        }
                                        Case (0x02)
                                        {
                                            Return ((RTO0 * 0x03E8))
                                        }
                                        Case (0x03)
                                        {
                                            Return (VOL0) /* \VOL0 */
                                        }
                                        Case (0x04)
                                        {
                                            Return (TCL0) /* \TCL0 */
                                        }
                                        Case (0x05)
                                        {
                                            Return (RCD0) /* \RCD0 */
                                        }
                                        Case (0x06)
                                        {
                                            Return (TRP0) /* \TRP0 */
                                        }
                                        Case (0x07)
                                        {
                                            Return (RAS0) /* \RAS0 */
                                        }

                                    }

                                    Break
                                }
                                Case (One)
                                {
                                    Switch (MOC2)
                                    {
                                        Case (One)
                                        {
                                            If ((MRCK == One))
                                            {
                                                Return (0x0532)
                                            }
                                            Else
                                            {
                                                Return (0x03E8)
                                            }
                                        }
                                        Case (0x02)
                                        {
                                            Return ((RTO1 * 0x03E8))
                                        }
                                        Case (0x03)
                                        {
                                            Return (VOL1) /* \VOL1 */
                                        }
                                        Case (0x04)
                                        {
                                            Return (TCL1) /* \TCL1 */
                                        }
                                        Case (0x05)
                                        {
                                            Return (RCD1) /* \RCD1 */
                                        }
                                        Case (0x06)
                                        {
                                            Return (TRP1) /* \TRP1 */
                                        }
                                        Case (0x07)
                                        {
                                            Return (RAS1) /* \RAS1 */
                                        }

                                    }

                                    Break
                                }
                                Case (0x02)
                                {
                                    Switch (MOC2)
                                    {
                                        Case (One)
                                        {
                                            If ((MRCK == One))
                                            {
                                                Return (0x0532)
                                            }
                                            Else
                                            {
                                                Return (0x03E8)
                                            }
                                        }
                                        Case (0x02)
                                        {
                                            Return ((RTO2 * 0x03E8))
                                        }
                                        Case (0x03)
                                        {
                                            Return (VOL2) /* \VOL2 */
                                        }
                                        Case (0x04)
                                        {
                                            Return (TCL2) /* \TCL2 */
                                        }
                                        Case (0x05)
                                        {
                                            Return (RCD2) /* \RCD2 */
                                        }
                                        Case (0x06)
                                        {
                                            Return (TRP2) /* \TRP2 */
                                        }
                                        Case (0x07)
                                        {
                                            Return (RAS2) /* \RAS2 */
                                        }

                                    }

                                    Break
                                }

                            }

                            Break
                        }

                    }
                }

                WCMD = Arg0
                WDID = Arg1
                WBUF = Arg2
                If ((Arg1 != 0x04))
                {
                    SMIV = SMIN /* \SMIN */
                }

                Return (Zero)
            }


        /* --- excerpt lines 42456-42480 --- */
            Method (LEDI, 0, NotSerialized)
            {
                Sleep (0x01F4)
                ICPC ()
                SRST ()
                RCPC ()
                CM72 = 0x9F
                Local0 = CM73 /* \_SB_.CM73 */
                ICPC ()
                SETB (Local0, One)
                RCPC ()
                Sleep (0x01F4)
                Local0 = Zero
                CM72 = 0x8B
                Local0 = CM73 /* \_SB_.CM73 */
                CM72 = 0x8C
                Local1 = CM73 /* \_SB_.CM73 */
                CM72 = 0x8D
                Local2 = CM73 /* \_SB_.CM73 */
                ICPC ()
                SETC (Local0, Local1, Local2, 0x04)
                RCPC ()
                Sleep (0x01F4)
            }


        /* --- excerpt lines 42783-42940 --- */
            Method (SETB, 2, Serialized)
            {
                IICB = Zero
                IICB = (I2CB & 0xFFFFFFFFFFFFFFF0)
                OperationRegion (ICB0, SystemMemory, IICB, 0x0300)
                Field (ICB0, DWordAcc, NoLock, Preserve)
                {
                    IC00,   8, 
                    Offset (0x04), 
                    IC04,   32, 
                    Offset (0x10), 
                    IC10,   32, 
                    Offset (0x1C), 
                    IC1C,   32, 
                    IC20,   32, 
                    Offset (0x6C), 
                    IC6C,   8, 
                    Offset (0x70), 
                    IC70,   32, 
                    Offset (0x7C), 
                    IC7C,   32, 
                    IC80,   32, 
                    Offset (0x9C), 
                    IC9C,   8, 
                    Offset (0x204), 
                    IC24,   8
                }

                Switch (ToInteger (Arg0))
                {
                    Case (Zero)
                    {
                        IBRI = One
                        Break
                    }
                    Case (One)
                    {
                        IBRI = 0x1A
                        Break
                    }
                    Case (0x03)
                    {
                        IBRI = 0x33
                        Break
                    }
                    Case (0x04)
                    {
                        IBRI = 0x4D
                        Break
                    }
                    Case (0x06)
                    {
                        IBRI = 0x66
                        Break
                    }
                    Case (0x07)
                    {
                        IBRI = 0x80
                        Break
                    }
                    Case (0x09)
                    {
                        IBRI = 0x99
                        Break
                    }
                    Case (0x0A)
                    {
                        IBRI = 0xB3
                        Break
                    }
                    Case (0x0C)
                    {
                        IBRI = 0xCC
                        Break
                    }
                    Case (0x0D)
                    {
                        IBRI = 0xE6
                        Break
                    }
                    Case (0x0F)
                    {
                        IBRI = 0xFF
                        Break
                    }
                    Default
                    {
                        IBRI = 0xFF
                        Break
                    }

                }

                If ((Arg1 == One))
                {
                    CM72 = 0x9F
                    CM73 = Arg0
                    CM72 = 0x8E
                    CM73 = IBRI /* \_SB_.IBRI */
                }

                R2CP = I2CP /* \_SB_.I2CP */
                R2CM = I2CM /* \_SB_.I2CM */
                I2CP = Zero
                While (One)
                {
                    I2CP = Zero
                    Local1 = (I2CP & 0x03)
                    If ((Local1 == Zero))
                    {
                        Break
                    }
                }

                I2CM = 0x06
                IC24 = 0x07
                IC6C = Zero
                IC04 = 0x60
                IC00 = 0x45
                IC1C = 0x74
                IC20 = 0xA0
                IC7C = 0x001C001C
                IC6C = One
                While (One)
                {
                    If ((IC9C == One))
                    {
                        Break
                    }
                }

                IC10 = 0x0412
                IICD ()
                Local0 = IBRI /* \_SB_.IBRI */
                Local0 += 0x0200
                IC10 = Local0
                IICD ()
                IC6C = Zero
                IC04 = 0x61
                IC00 = 0x45
                IC1C = 0x74
                IC20 = 0xA0
                IC7C = 0x001C001C
                IC6C = One
                While (One)
                {
                    If ((IC9C == One))
                    {
                        Break
                    }
                }

                IC10 = 0x0412
                Local0 = IBRI /* \_SB_.IBRI */
                Local0 += 0x0200
                IC10 = Local0
                IICD ()
            }

        /* End of excerpt: closing braces for AMW1 device / scope omitted. */
