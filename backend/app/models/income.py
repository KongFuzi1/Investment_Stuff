"""
Income and tax models
"""
from sqlalchemy import Column, String, Numeric, ForeignKey, Date, Text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
import uuid

from ..core.database import Base


class Tulu(Base):
    """Income (Tulu)"""
    __tablename__ = "tulu"
    
    tulu_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    portfell_id = Column(UUID(as_uuid=True), ForeignKey("portfell.portfell_id"), nullable=False)
    tulu_tyyp_id = Column(UUID(as_uuid=True), ForeignKey("tulu_tyyp.tulu_tyyp_id"), nullable=False)
    finantsvara_id = Column(UUID(as_uuid=True), ForeignKey("finantsvara.finantsvara_id"))
    transaktsiooniseos_id = Column(UUID(as_uuid=True), ForeignKey("transaktsiooniseos.transaktsiooniseos_id"))
    summa = Column(Numeric(12, 2), nullable=False)
    kuupaev = Column(Date, nullable=False)
    created_at = Column(Text, server_default=func.now())
    
    # Relationships
    portfell = relationship("Portfell", back_populates="tulud")
    tulu_tyyp = relationship("TuluTyyp", back_populates="tulud")
    finantsvara = relationship("Finantsvara", back_populates="tulud")
    transaktsiooniseos = relationship("Transaktsiooniseos", back_populates="tulud")
    maksustatud_tulud = relationship("MaksustatudTulu", back_populates="tulu")


class MaksustatudTulu(Base):
    """Taxed income (Maksustatud tulu)"""
    __tablename__ = "maksustatud_tulu"
    
    maksustatud_tulu_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    tulu_id = Column(UUID(as_uuid=True), ForeignKey("tulu.tulu_id"), nullable=False)
    maksu_tyyp_id = Column(UUID(as_uuid=True), ForeignKey("maksu_tyyp.maksu_tyyp_id"), nullable=False)
    kuupaev = Column(Date, nullable=False)
    maksustatav_summa = Column(Numeric(12, 2), nullable=False)
    kasutatud_maar = Column(Numeric(5, 2), nullable=False)
    maksu_summa = Column(Numeric(12, 2), nullable=False)
    created_at = Column(Text, server_default=func.now())
    
    # Relationships
    tulu = relationship("Tulu", back_populates="maksustatud_tulud")
    maksu_tyyp = relationship("MaksuTyyp", back_populates="maksustatud_tulud")

