"""
Portfolio models
"""
from sqlalchemy import Column, String, Boolean, Numeric, ForeignKey, Text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
import uuid

from ..core.database import Base


class Portfell(Base):
    """Portfolio (Portfell)"""
    __tablename__ = "portfell"
    
    portfell_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    kasutaja_id = Column(UUID(as_uuid=True), ForeignKey("kasutaja.kasutaja_id"), nullable=False)
    nimi = Column(String(50), nullable=False)
    kirjeldus = Column(String(512))
    riski_tase = Column(String(20), nullable=False, default="MOODNE")  # MADAL, MOODNE, KARGE, AGGRESSIIVNE
    on_aktiivne = Column(Boolean, nullable=False, default=True)
    pohivaluuta_id = Column(UUID(as_uuid=True), ForeignKey("valuuta.valuuta_id"), nullable=False)
    created_at = Column(Text, server_default=func.now())
    updated_at = Column(Text, server_default=func.now())
    
    # Relationships
    kasutaja = relationship("Kasutaja", back_populates="portfellid")
    pohivaluuta = relationship("Valuuta", back_populates="portfellid")
    positsioonid = relationship("FinantsvaraPortfellis", back_populates="portfell")
    tehingud = relationship("Tehing", back_populates="portfell")
    tulud = relationship("Tulu", back_populates="portfell")


class FinantsvaraPortfellis(Base):
    """Asset in portfolio (Finantsvara portfellis)"""
    __tablename__ = "finantsvara_portfellis"
    
    finantsvara_portfellis_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    portfell_id = Column(UUID(as_uuid=True), ForeignKey("portfell.portfell_id"), nullable=False)
    finantsvara_id = Column(UUID(as_uuid=True), ForeignKey("finantsvara.finantsvara_id"), nullable=False)
    kogus = Column(Numeric(12, 6))
    keskmine_soetushind = Column(Numeric(12, 4))
    esimese_ostu_aeg = Column(Text, nullable=False)  # TIMESTAMPTZ
    viimase_ostu_aeg = Column(Text, nullable=False)  # TIMESTAMPTZ
    updated_at = Column(Text, server_default=func.now())
    
    # Relationships
    portfell = relationship("Portfell", back_populates="positsioonid")
    finantsvara = relationship("Finantsvara", back_populates="positsioonid")

